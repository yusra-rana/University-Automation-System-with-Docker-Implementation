-- LAB 16 Part 6: Indexing. Run one block at a time.
-- Query: attendance for one week (used for weekly attendance reports).

-- Block 1: setup, add 30000 temporary test rows
USE UAMS_Final;
GO
DROP INDEX IF EXISTS IX_Attendance_ClassDate ON Academic.Attendance;
DELETE FROM Academic.Attendance WHERE ClassDate < '2010-01-01';
INSERT INTO Academic.Attendance (EnrollmentID, ClassDate, Status)
SELECT e.EnrollmentID, DATEADD(DAY, n.n, '1990-01-01'), 'Present'
FROM Academic.Enrollment e
CROSS JOIN (SELECT TOP (5000) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) - 1 AS n
    FROM sys.all_objects a CROSS JOIN sys.all_objects b) n;
UPDATE STATISTICS Academic.Attendance;
GO

-- Block 2: BEFORE index (save the plan and the Messages tab)
SET STATISTICS IO, TIME ON;
SET STATISTICS XML ON;
GO
SELECT EnrollmentID, ClassDate, Status FROM Academic.Attendance
WHERE ClassDate BETWEEN '2000-01-01' AND '2000-01-07';
GO
SET STATISTICS XML OFF;
GO

-- Block 3: create the index
CREATE NONCLUSTERED INDEX IX_Attendance_ClassDate
ON Academic.Attendance (ClassDate) INCLUDE (EnrollmentID, Status);
GO

-- Block 4: AFTER index (same query)
SET STATISTICS XML ON;
GO
SELECT EnrollmentID, ClassDate, Status FROM Academic.Attendance
WHERE ClassDate BETWEEN '2000-01-01' AND '2000-01-07';
GO
SET STATISTICS XML OFF;
SET STATISTICS IO, TIME OFF;
GO

-- Block 5: cleanup, run only after taking screenshots
DELETE FROM Academic.Attendance WHERE ClassDate < '2010-01-01';
GO

/* Report: compare the operator (scan or seek), logical reads, rows and elapsed time
from your own output. Cost of the index: extra storage, and every INSERT, UPDATE of
these columns and DELETE must also maintain it. */
