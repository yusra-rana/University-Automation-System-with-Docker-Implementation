-- LAB 16 Part 3: UAMS on SQL Server. All data is fictional.
-- Repeatable: drops and recreates the Academic tables. Run the whole file.
IF DB_ID('UAMS_Final') IS NULL CREATE DATABASE UAMS_Final;
GO
USE UAMS_Final;
GO
IF SCHEMA_ID('Academic') IS NULL EXEC('CREATE SCHEMA Academic');
GO
DROP TABLE IF EXISTS Academic.Attendance, Academic.Fee, Academic.Result,
    Academic.Assessment, Academic.Enrollment, Academic.Section, Academic.Semester,
    Academic.Course, Academic.Instructor, Academic.Student, Academic.Program,
    Academic.Department;
GO

CREATE TABLE Academic.Department (
    DepartmentID INT IDENTITY CONSTRAINT PK_Department PRIMARY KEY,
    DeptCode VARCHAR(10) NOT NULL CONSTRAINT UQ_Department_Code UNIQUE,
    DeptName VARCHAR(100) NOT NULL CONSTRAINT UQ_Department_Name UNIQUE
);
CREATE TABLE Academic.Program (
    ProgramID INT IDENTITY CONSTRAINT PK_Program PRIMARY KEY,
    DepartmentID INT NOT NULL CONSTRAINT FK_Program_Department REFERENCES Academic.Department,
    ProgramCode VARCHAR(10) NOT NULL CONSTRAINT UQ_Program_Code UNIQUE,
    ProgramName VARCHAR(100) NOT NULL,
    DurationSemesters INT NOT NULL CONSTRAINT DF_Program_Duration DEFAULT 8
        CONSTRAINT CK_Program_Duration CHECK (DurationSemesters BETWEEN 2 AND 12)
);
CREATE TABLE Academic.Student (
    StudentID CHAR(4) CONSTRAINT PK_Student PRIMARY KEY,
    ProgramID INT NOT NULL CONSTRAINT FK_Student_Program REFERENCES Academic.Program,
    FullName VARCHAR(100) NOT NULL,
    Email VARCHAR(120) NOT NULL CONSTRAINT UQ_Student_Email UNIQUE,
    AdmissionDate DATE NOT NULL CONSTRAINT DF_Student_Admission DEFAULT GETDATE(),
    Status VARCHAR(10) NOT NULL CONSTRAINT DF_Student_Status DEFAULT 'Active'
        CONSTRAINT CK_Student_Status CHECK (Status IN ('Active','Graduated','Suspended'))
);
CREATE TABLE Academic.Instructor (
    InstructorID INT IDENTITY CONSTRAINT PK_Instructor PRIMARY KEY,
    DepartmentID INT NOT NULL CONSTRAINT FK_Instructor_Department REFERENCES Academic.Department,
    FullName VARCHAR(100) NOT NULL,
    Email VARCHAR(120) NOT NULL CONSTRAINT UQ_Instructor_Email UNIQUE
);
CREATE TABLE Academic.Course (
    CourseCode VARCHAR(10) CONSTRAINT PK_Course PRIMARY KEY,
    DepartmentID INT NOT NULL CONSTRAINT FK_Course_Department REFERENCES Academic.Department,
    Title VARCHAR(100) NOT NULL,
    CreditHours INT NOT NULL CONSTRAINT CK_Course_Credits CHECK (CreditHours BETWEEN 1 AND 4)
);
CREATE TABLE Academic.Semester (
    SemesterID INT IDENTITY CONSTRAINT PK_Semester PRIMARY KEY,
    SemesterName VARCHAR(20) NOT NULL CONSTRAINT UQ_Semester_Name UNIQUE,
    StartDate DATE NOT NULL,
    EndDate DATE NOT NULL,
    CONSTRAINT CK_Semester_Dates CHECK (EndDate > StartDate)
);
CREATE TABLE Academic.Section (
    SectionID CHAR(5) CONSTRAINT PK_Section PRIMARY KEY,
    CourseCode VARCHAR(10) NOT NULL CONSTRAINT FK_Section_Course REFERENCES Academic.Course,
    SemesterID INT NOT NULL CONSTRAINT FK_Section_Semester REFERENCES Academic.Semester,
    InstructorID INT NOT NULL CONSTRAINT FK_Section_Instructor REFERENCES Academic.Instructor,
    SectionName VARCHAR(10) NOT NULL,
    Capacity INT NOT NULL CONSTRAINT DF_Section_Capacity DEFAULT 40
        CONSTRAINT CK_Section_Capacity CHECK (Capacity > 0)
);
CREATE TABLE Academic.Enrollment (
    EnrollmentID INT IDENTITY CONSTRAINT PK_Enrollment PRIMARY KEY,
    StudentID CHAR(4) NOT NULL CONSTRAINT FK_Enrollment_Student REFERENCES Academic.Student,
    SectionID CHAR(5) NOT NULL CONSTRAINT FK_Enrollment_Section REFERENCES Academic.Section,
    EnrollDate DATE NOT NULL CONSTRAINT DF_Enrollment_Date DEFAULT GETDATE(),
    Status VARCHAR(10) NOT NULL CONSTRAINT DF_Enrollment_Status DEFAULT 'Enrolled'
        CONSTRAINT CK_Enrollment_Status CHECK (Status IN ('Enrolled','Dropped','Completed')),
    CONSTRAINT UQ_Enrollment UNIQUE (StudentID, SectionID)
);
CREATE TABLE Academic.Assessment (
    AssessmentID INT IDENTITY CONSTRAINT PK_Assessment PRIMARY KEY,
    SectionID CHAR(5) NOT NULL CONSTRAINT FK_Assessment_Section REFERENCES Academic.Section,
    Title VARCHAR(50) NOT NULL,
    TotalMarks DECIMAL(5,2) NOT NULL CONSTRAINT CK_Assessment_Total CHECK (TotalMarks > 0),
    Weightage DECIMAL(5,2) NOT NULL CONSTRAINT CK_Assessment_Weight CHECK (Weightage BETWEEN 0 AND 100)
);
CREATE TABLE Academic.Result (
    ResultID INT IDENTITY CONSTRAINT PK_Result PRIMARY KEY,
    AssessmentID INT NOT NULL CONSTRAINT FK_Result_Assessment REFERENCES Academic.Assessment,
    EnrollmentID INT NOT NULL CONSTRAINT FK_Result_Enrollment REFERENCES Academic.Enrollment,
    ObtainedMarks DECIMAL(5,2) NOT NULL CONSTRAINT CK_Result_Marks CHECK (ObtainedMarks >= 0),
    CONSTRAINT UQ_Result UNIQUE (AssessmentID, EnrollmentID)
);
CREATE TABLE Academic.Fee (
    FeeID INT IDENTITY CONSTRAINT PK_Fee PRIMARY KEY,
    StudentID CHAR(4) NOT NULL CONSTRAINT FK_Fee_Student REFERENCES Academic.Student,
    SemesterID INT NOT NULL CONSTRAINT FK_Fee_Semester REFERENCES Academic.Semester,
    Amount DECIMAL(10,2) NOT NULL CONSTRAINT CK_Fee_Amount CHECK (Amount > 0),
    PaidAmount DECIMAL(10,2) NOT NULL CONSTRAINT DF_Fee_Paid DEFAULT 0,
    DueDate DATE NOT NULL,
    CONSTRAINT CK_Fee_Paid CHECK (PaidAmount >= 0 AND PaidAmount <= Amount),
    CONSTRAINT UQ_Fee UNIQUE (StudentID, SemesterID)
);
CREATE TABLE Academic.Attendance (
    AttendanceID INT IDENTITY CONSTRAINT PK_Attendance PRIMARY KEY,
    EnrollmentID INT NOT NULL CONSTRAINT FK_Attendance_Enrollment REFERENCES Academic.Enrollment,
    ClassDate DATE NOT NULL,
    Status VARCHAR(7) NOT NULL CONSTRAINT DF_Attendance_Status DEFAULT 'Present'
        CONSTRAINT CK_Attendance_Status CHECK (Status IN ('Present','Absent','Late')),
    CONSTRAINT UQ_Attendance UNIQUE (EnrollmentID, ClassDate)
);
GO

-- Sample data, parents first
INSERT INTO Academic.Department (DeptCode, DeptName) VALUES
('CS','Computer Science'), ('SE','Software Engineering');
INSERT INTO Academic.Program (DepartmentID, ProgramCode, ProgramName) VALUES
(1,'BSCS','BS Computer Science'), (2,'BSSE','BS Software Engineering');
INSERT INTO Academic.Student (StudentID, ProgramID, FullName, Email, AdmissionDate) VALUES
('S001',1,'Ali Raza','ali.raza@example.edu','2024-09-01'),
('S002',1,'Sara Khan','sara.khan@example.edu','2024-09-01'),
('S003',2,'Hamza Ahmed','hamza.ahmed@example.edu','2025-09-01');
INSERT INTO Academic.Instructor (DepartmentID, FullName, Email) VALUES
(1,'Dr. Nadia','nadia@example.edu'), (1,'Mr. Bilal','bilal@example.edu'),
(2,'Ms. Hina','hina@example.edu');
INSERT INTO Academic.Course (CourseCode, DepartmentID, Title, CreditHours) VALUES
('CS301',1,'Advanced DBMS',3), ('CS302',1,'Operating Systems',3),
('CS303',1,'Computer Networks',3), ('SE201',2,'Software Design',3);
INSERT INTO Academic.Semester (SemesterName, StartDate, EndDate) VALUES
('Fall 2026','2026-09-01','2027-01-15');
INSERT INTO Academic.Section (SectionID, CourseCode, SemesterID, InstructorID, SectionName) VALUES
('SEC01','CS301',1,1,'A'), ('SEC02','CS302',1,2,'A'),
('SEC03','CS303',1,2,'A'), ('SEC04','SE201',1,3,'A');
INSERT INTO Academic.Enrollment (StudentID, SectionID, EnrollDate) VALUES
('S001','SEC01','2026-09-02'), ('S001','SEC02','2026-09-02'),
('S002','SEC01','2026-09-02'), ('S002','SEC03','2026-09-03'),
('S003','SEC04','2026-09-03'), ('S003','SEC02','2026-09-03');
INSERT INTO Academic.Assessment (SectionID, Title, TotalMarks, Weightage) VALUES
('SEC01','Midterm',30,30), ('SEC02','Midterm',30,30);
INSERT INTO Academic.Result (AssessmentID, EnrollmentID, ObtainedMarks) VALUES
(1,1,25), (1,3,28), (2,2,22), (2,6,19);
INSERT INTO Academic.Fee (StudentID, SemesterID, Amount, PaidAmount, DueDate) VALUES
('S001',1,80000,80000,'2026-09-15'), ('S002',1,80000,40000,'2026-09-15'),
('S003',1,75000,0,'2026-09-15');
INSERT INTO Academic.Attendance (EnrollmentID, ClassDate, Status) VALUES
(1,'2026-09-07','Present'), (1,'2026-09-14','Absent'), (2,'2026-09-08','Present'),
(3,'2026-09-07','Late'), (5,'2026-09-09','Present');
GO

-- Evidence 1: row counts
SELECT 'Student' AS TableName, COUNT(*) AS TotalRows FROM Academic.Student
UNION ALL SELECT 'Enrollment', COUNT(*) FROM Academic.Enrollment
UNION ALL SELECT 'Result', COUNT(*) FROM Academic.Result;
GO
-- Evidence 2: invalid insert rejected by the foreign key (student S999 does not exist)
BEGIN TRY
    INSERT INTO Academic.Enrollment (StudentID, SectionID) VALUES ('S999','SEC01');
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
END CATCH;
GO
-- Assumption 7 and the marks limit span several tables; a trigger in Part 4 enforces them.
