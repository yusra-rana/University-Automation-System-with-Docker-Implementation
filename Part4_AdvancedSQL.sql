-- LAB 16 Part 4: Advanced SQL. Run Part3_SQLServer.sql first.
USE UAMS_Final;
GO
-- JOIN 1: students with their program and department
SELECT s.StudentID, s.FullName, p.ProgramName, d.DeptName
FROM Academic.Student s
JOIN Academic.Program p ON p.ProgramID = s.ProgramID
JOIN Academic.Department d ON d.DepartmentID = p.DepartmentID;

-- JOIN 2: each student's courses and instructors
SELECT s.FullName, c.Title, se.SectionName, i.FullName AS Instructor
FROM Academic.Enrollment e
JOIN Academic.Student s ON s.StudentID = e.StudentID
JOIN Academic.Section se ON se.SectionID = e.SectionID
JOIN Academic.Course c ON c.CourseCode = se.CourseCode
JOIN Academic.Instructor i ON i.InstructorID = se.InstructorID
ORDER BY s.FullName;

-- JOIN 3 (LEFT JOIN): all sections with number of students
SELECT se.SectionID, se.CourseCode, COUNT(e.EnrollmentID) AS TotalStudents
FROM Academic.Section se
LEFT JOIN Academic.Enrollment e ON e.SectionID = se.SectionID
GROUP BY se.SectionID, se.CourseCode;

-- SUBQUERY 1 (scalar): results above the average marks
SELECT r.ResultID, r.ObtainedMarks
FROM Academic.Result r
WHERE r.ObtainedMarks > (SELECT AVG(ObtainedMarks) FROM Academic.Result);

-- SUBQUERY 2 (multi-row): students enrolled in CS301
SELECT s.StudentID, s.FullName
FROM Academic.Student s
WHERE s.StudentID IN (SELECT e.StudentID FROM Academic.Enrollment e
    JOIN Academic.Section se ON se.SectionID = e.SectionID
    WHERE se.CourseCode = 'CS301');

-- EXISTS: students who still owe fee
SELECT s.StudentID, s.FullName
FROM Academic.Student s
WHERE EXISTS (SELECT 1 FROM Academic.Fee f
    WHERE f.StudentID = s.StudentID AND f.PaidAmount < f.Amount);

-- CTE: attendance percentage per enrollment (Late counts as attended)
WITH AttendanceSummary AS (
    SELECT EnrollmentID, COUNT(*) AS Classes,
           SUM(CASE WHEN Status IN ('Present','Late') THEN 1 ELSE 0 END) AS Attended
    FROM Academic.Attendance
    GROUP BY EnrollmentID
)
SELECT s.FullName, e.SectionID, 100.0 * a.Attended / a.Classes AS Percentage
FROM AttendanceSummary a
JOIN Academic.Enrollment e ON e.EnrollmentID = a.EnrollmentID
JOIN Academic.Student s ON s.StudentID = e.StudentID;

-- WINDOW 1: rank students within each assessment
SELECT r.AssessmentID, e.StudentID, r.ObtainedMarks,
       RANK() OVER (PARTITION BY r.AssessmentID ORDER BY r.ObtainedMarks DESC) AS Position
FROM Academic.Result r
JOIN Academic.Enrollment e ON e.EnrollmentID = r.EnrollmentID;

-- WINDOW 2: running total of fee collected
SELECT StudentID, PaidAmount,
       SUM(PaidAmount) OVER (ORDER BY StudentID ROWS UNBOUNDED PRECEDING) AS RunningTotal
FROM Academic.Fee;
GO

-- VIEW: fee status
CREATE OR ALTER VIEW Academic.vw_FeeStatus AS
SELECT s.StudentID, s.FullName, f.Amount, f.PaidAmount, f.Amount - f.PaidAmount AS Balance,
       CASE WHEN f.PaidAmount = f.Amount THEN 'Paid'
            WHEN f.DueDate < CAST(GETDATE() AS DATE) THEN 'Overdue'
            ELSE 'Pending' END AS FeeStatus
FROM Academic.Fee f
JOIN Academic.Student s ON s.StudentID = f.StudentID;
GO
SELECT StudentID, FullName, Balance, FeeStatus FROM Academic.vw_FeeStatus;
GO

-- STORED PROCEDURE: one student's enrolled courses
CREATE OR ALTER PROCEDURE Academic.usp_StudentCourses @StudentID CHAR(4) AS
BEGIN
    SET NOCOUNT ON;
    SELECT e.StudentID, c.CourseCode, c.Title, e.Status
    FROM Academic.Enrollment e
    JOIN Academic.Section se ON se.SectionID = e.SectionID
    JOIN Academic.Course c ON c.CourseCode = se.CourseCode
    WHERE e.StudentID = @StudentID;
END;
GO
EXEC Academic.usp_StudentCourses @StudentID = 'S001';
GO

-- TRIGGER: a result must match the section and must not exceed total marks
CREATE OR ALTER TRIGGER Academic.trg_Result_Validate ON Academic.Result
AFTER INSERT, UPDATE AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM inserted r
        JOIN Academic.Assessment a ON a.AssessmentID = r.AssessmentID
        JOIN Academic.Enrollment e ON e.EnrollmentID = r.EnrollmentID
        WHERE r.ObtainedMarks > a.TotalMarks OR a.SectionID <> e.SectionID)
        THROW 50001, 'Invalid result: marks exceed total or section does not match.', 1;
END;
GO
-- Verify trigger: 35 out of 30 must be rejected
BEGIN TRY
    UPDATE Academic.Result SET ObtainedMarks = 35 WHERE ResultID = 1;
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
END CATCH;
SELECT ResultID, ObtainedMarks FROM Academic.Result WHERE ResultID = 1; -- unchanged
GO
