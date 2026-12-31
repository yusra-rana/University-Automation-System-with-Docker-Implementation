# Part 2: Normalization (UNF to 3NF)

## Business rules
1. A student has one StudentID and belongs to one program.
2. A program belongs to one department.
3. A section teaches one course and has one instructor.
4. A course has one title and one credit-hour value.
5. A student can enroll in many sections, but in each section only once.

## UNF
StudentRegistration(**StudentID**, StudentName, ProgramCode, ProgramName, DeptCode, DeptName, {SectionID, CourseCode, CourseTitle, CreditHours, InstructorID, InstructorName, EnrollDate})

| StudentID | StudentName | ProgramCode | SectionID | CourseCode | InstructorName |
|---|---|---|---|---|---|
| S001 | Ali Raza | BSCS | SEC01, SEC02 | CS301, CS302 | Dr. Nadia, Mr. Bilal |

The part in { } is a repeating group: one cell holds several values.

## 1NF
Each section gets its own row, so every value is atomic.

R(**StudentID, SectionID**, StudentName, ProgramCode, ProgramName, DeptCode, DeptName, CourseCode, CourseTitle, CreditHours, InstructorID, InstructorName, EnrollDate)

| StudentID | SectionID | StudentName | CourseCode | InstructorName |
|---|---|---|---|---|
| S001 | SEC01 | Ali Raza | CS301 | Dr. Nadia |
| S001 | SEC02 | Ali Raza | CS302 | Mr. Bilal |

Problem: student details repeat for every enrollment.

## Functional dependencies
- StudentID → StudentName, ProgramCode
- ProgramCode → ProgramName, DeptCode
- DeptCode → DeptName
- SectionID → CourseCode, InstructorID
- CourseCode → CourseTitle, CreditHours
- InstructorID → InstructorName
- (StudentID, SectionID) → EnrollDate

## 2NF: remove partial dependencies
Some attributes depend on only part of the key (StudentID, SectionID), so they move out.

- Student(**StudentID**, StudentName, ProgramCode, ProgramName, DeptCode, DeptName)
- SectionInfo(**SectionID**, CourseCode, CourseTitle, CreditHours, InstructorID, InstructorName)
- Enrollment(**StudentID, SectionID**, EnrollDate)

## 3NF: remove transitive dependencies
Example: StudentID → ProgramCode → DeptCode → DeptName.

| Relation | Primary key | Foreign keys |
|---|---|---|
| Student(StudentID, StudentName, ProgramCode) | StudentID | ProgramCode |
| Program(ProgramCode, ProgramName, DeptCode) | ProgramCode | DeptCode |
| Department(DeptCode, DeptName) | DeptCode | none |
| Section(SectionID, CourseCode, InstructorID) | SectionID | CourseCode, InstructorID |
| Course(CourseCode, CourseTitle, CreditHours) | CourseCode | none |
| Instructor(InstructorID, InstructorName) | InstructorID | none |
| Enrollment(StudentID, SectionID, EnrollDate) | (StudentID, SectionID) | StudentID, SectionID |

Each decomposition removes repeated data and prevents update, insert and delete anomalies.

**Note:** the SQL Server design uses surrogate keys (such as DepartmentID, ProgramID and EnrollmentID) and keeps the natural keys UNIQUE.
