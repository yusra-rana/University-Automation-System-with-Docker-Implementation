# Part 1: UAMS Database Design

```mermaid
erDiagram
    DEPARTMENT ||--o{ PROGRAM : offers
    DEPARTMENT ||--o{ INSTRUCTOR : employs
    DEPARTMENT ||--o{ COURSE : owns
    PROGRAM ||--o{ STUDENT : admits
    COURSE ||--o{ SECTION : "offered as"
    SEMESTER ||--o{ SECTION : schedules
    INSTRUCTOR ||--o{ SECTION : teaches
    STUDENT ||--o{ ENROLLMENT : makes
    SECTION ||--o{ ENROLLMENT : has
    SECTION ||--o{ ASSESSMENT : sets
    ASSESSMENT ||--o{ RESULT : produces
    ENROLLMENT ||--o{ RESULT : receives
    ENROLLMENT ||--o{ ATTENDANCE : records
    STUDENT ||--o{ FEE : charged
    SEMESTER ||--o{ FEE : "billed in"

    DEPARTMENT { int DepartmentID PK
        string DeptCode UK
        string DeptName UK }
    PROGRAM { int ProgramID PK
        int DepartmentID FK
        string ProgramCode UK
        string ProgramName
        int DurationSemesters }
    STUDENT { string StudentID PK
        int ProgramID FK
        string FullName
        string Email UK
        date AdmissionDate
        string Status }
    INSTRUCTOR { int InstructorID PK
        int DepartmentID FK
        string FullName
        string Email UK }
    COURSE { string CourseCode PK
        int DepartmentID FK
        string Title
        int CreditHours }
    SEMESTER { int SemesterID PK
        string SemesterName UK
        date StartDate
        date EndDate }
    SECTION { string SectionID PK
        string CourseCode FK
        int SemesterID FK
        int InstructorID FK
        string SectionName
        int Capacity }
    ENROLLMENT { int EnrollmentID PK
        string StudentID FK
        string SectionID FK
        date EnrollDate
        string Status }
    ASSESSMENT { int AssessmentID PK
        string SectionID FK
        string Title
        decimal TotalMarks
        decimal Weightage }
    RESULT { int ResultID PK
        int AssessmentID FK
        int EnrollmentID FK
        decimal ObtainedMarks }
    FEE { int FeeID PK
        string StudentID FK
        int SemesterID FK
        decimal Amount
        decimal PaidAmount
        date DueDate }
    ATTENDANCE { int AttendanceID PK
        int EnrollmentID FK
        date ClassDate
        string Status }
```

## Cardinality and participation
All relationships are one-to-many. Every child row **must** have its parent (mandatory, FK NOT NULL). A parent **may** have zero or many children (optional).

## Many-to-many resolution
- Student and Section: resolved by **Enrollment**.
- Assessment and Enrollment: resolved by **Result**.

## Assumptions
1. A student belongs to exactly one program.
2. A section has one course, one semester and one instructor.
3. A student enrolls in a section only once: UNIQUE (StudentID, SectionID).
4. One result per student per assessment: UNIQUE (AssessmentID, EnrollmentID).
5. One fee record per student per semester: UNIQUE (StudentID, SemesterID).
6. One attendance record per enrollment per date: UNIQUE (EnrollmentID, ClassDate).
7. A result's assessment and enrollment must belong to the same section.
8. ObtainedMarks cannot exceed TotalMarks, and PaidAmount cannot exceed Amount.
9. Fee status is derived from Amount, PaidAmount and DueDate, so it is not stored.
