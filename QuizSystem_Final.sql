/* =====================================================================
   Quiz Examination System  -  SQL Server (T-SQL)
   Database: QuizSystem
   Run the WHOLE script once (SSMS -> New Query -> Execute).
     PART 1  Create database + 13 tables + constraints   (core)
     PART 2  Sample data
     PART 3  Test queries
     PART 4  Constraint tests   (run each line alone, each must FAIL)
     PART 5  Optional bonus: view + stored procedure (transaction)
   ===================================================================== */

USE master;
GO
IF DB_ID('QuizSystem') IS NOT NULL
BEGIN
    ALTER DATABASE QuizSystem SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE QuizSystem;
END
GO
CREATE DATABASE QuizSystem;
GO
USE QuizSystem;
GO

/* ======================= PART 1: TABLES ============================== */

CREATE TABLE Department
(
    DeptID         INT IDENTITY(1,1) PRIMARY KEY,
    DepartmentName NVARCHAR(100) NOT NULL
);
GO

CREATE TABLE Student
(
    StudentID INT IDENTITY(1,1) PRIMARY KEY,
    Name      NVARCHAR(100) NOT NULL,
    Email     NVARCHAR(100) NOT NULL UNIQUE,
    Phone     NVARCHAR(12),
    Password  NVARCHAR(255) NOT NULL,
    Level     INT,
    DeptID    INT NOT NULL,
    FOREIGN KEY (DeptID) REFERENCES Department(DeptID),
    CHECK (Level BETWEEN 1 AND 4)
);
GO

CREATE TABLE Instructor
(
    InstructorID  INT IDENTITY(1,1) PRIMARY KEY,
    Name          NVARCHAR(100) NOT NULL,
    Email         NVARCHAR(100) NOT NULL UNIQUE,
    Password      NVARCHAR(255) NOT NULL,
    AcademicTitle NVARCHAR(50),
    DeptID        INT NOT NULL,
    FOREIGN KEY (DeptID) REFERENCES Department(DeptID)
);
GO

CREATE TABLE Course
(
    CourseID          INT IDENTITY(1,1) PRIMARY KEY,
    CourseName        NVARCHAR(100) NOT NULL,
    CourseCode        NVARCHAR(20)  NOT NULL UNIQUE,
    CreditHours       INT,
    CourseDescription NVARCHAR(MAX),
    DeptID            INT NOT NULL,
    InstructorID      INT NOT NULL,
    FOREIGN KEY (DeptID)       REFERENCES Department(DeptID),
    FOREIGN KEY (InstructorID) REFERENCES Instructor(InstructorID),
    CHECK (CreditHours > 0)
);
GO

CREATE TABLE Enrollment
(
    EnrollmentID   INT IDENTITY(1,1) PRIMARY KEY,
    EnrollmentDate DATE NOT NULL,
    StudentID      INT NOT NULL,
    CourseID       INT NOT NULL,
    FOREIGN KEY (StudentID) REFERENCES Student(StudentID),
    FOREIGN KEY (CourseID)  REFERENCES Course(CourseID),
    UNIQUE (StudentID, CourseID)
);
GO

CREATE TABLE QuestionType
(
    TypeID   INT IDENTITY(1,1) PRIMARY KEY,
    TypeName NVARCHAR(50) NOT NULL,
    CourseID INT NOT NULL,
    FOREIGN KEY (CourseID) REFERENCES Course(CourseID)
);
GO

CREATE TABLE Question
(
    QuestionID   INT IDENTITY(1,1) PRIMARY KEY,
    QuestionText NVARCHAR(MAX) NOT NULL,
    Marks        DECIMAL(5,2) NOT NULL,
    TypeID       INT NOT NULL,
    FOREIGN KEY (TypeID) REFERENCES QuestionType(TypeID),
    CHECK (Marks > 0)
);
GO

CREATE TABLE AnswerOption
(
    OptionID   INT IDENTITY(1,1) PRIMARY KEY,
    OptionText NVARCHAR(255) NOT NULL,
    IsCorrect  BIT NOT NULL DEFAULT 0,
    QuestionID INT NOT NULL,
    FOREIGN KEY (QuestionID) REFERENCES Question(QuestionID)
);
GO

CREATE TABLE Quiz
(
    QuizID       INT IDENTITY(1,1) PRIMARY KEY,
    TitleSubject NVARCHAR(150) NOT NULL,
    Duration     INT NOT NULL,
    PassMark     DECIMAL(5,2) NOT NULL,
    StartTime    DATETIME NOT NULL,
    EndTime      DATETIME NOT NULL,
    CourseID     INT NOT NULL,
    InstructorID INT NOT NULL,
    FOREIGN KEY (CourseID)     REFERENCES Course(CourseID),
    FOREIGN KEY (InstructorID) REFERENCES Instructor(InstructorID),
    CHECK (EndTime > StartTime),
    CHECK (Duration > 0),
    CHECK (PassMark >= 0)
);
GO

CREATE TABLE QuizQuestion
(
    QuizQuestionID INT IDENTITY(1,1) PRIMARY KEY,
    Marks          DECIMAL(5,2) NOT NULL,
    qOrder         INT NOT NULL,
    QuizID         INT NOT NULL,
    QuestionID     INT NOT NULL,
    FOREIGN KEY (QuizID)     REFERENCES Quiz(QuizID),
    FOREIGN KEY (QuestionID) REFERENCES Question(QuestionID),
    UNIQUE (QuizID, QuestionID),
    CHECK (Marks > 0)
);
GO

CREATE TABLE QuizAttempt
(
    AttemptID      INT IDENTITY(1,1) PRIMARY KEY,
    Status         NVARCHAR(20) NOT NULL,
    Result         NVARCHAR(4),
    Score          DECIMAL(5,2),
    StartTime      DATETIME NOT NULL,
    SubmissionTime DATETIME,
    StudentID      INT NOT NULL,
    QuizID         INT NOT NULL,
    FOREIGN KEY (StudentID) REFERENCES Student(StudentID),
    FOREIGN KEY (QuizID)    REFERENCES Quiz(QuizID),
    CHECK (Result IN ('Pass', 'Fail')),
    CHECK (Status IN ('InProgress', 'Submitted', 'Graded')),
    CHECK (Score >= 0),
    CHECK (SubmissionTime IS NULL OR SubmissionTime >= StartTime)
);
GO

CREATE TABLE StudentAnswer
(
    StudentAnswerID INT IDENTITY(1,1) PRIMARY KEY,
    AnswerText      NVARCHAR(MAX),
    IsCorrect       BIT,
    MarksAwarded    DECIMAL(5,2) DEFAULT 0,
    AttemptID       INT NOT NULL,
    QuestionID      INT NOT NULL,
    OptionID        INT NULL,          -- the option the student selected (NULL for written answers)
    FOREIGN KEY (AttemptID)  REFERENCES QuizAttempt(AttemptID),
    FOREIGN KEY (QuestionID) REFERENCES Question(QuestionID),
    FOREIGN KEY (OptionID)   REFERENCES AnswerOption(OptionID),
    UNIQUE (AttemptID, QuestionID)
);
GO

CREATE TABLE NotificationResult
(
    NotificationID INT IDENTITY(1,1) PRIMARY KEY,
    Message        NVARCHAR(255) NOT NULL,
    SentTime       DATETIME NOT NULL DEFAULT GETDATE(),
    IsRead         BIT NOT NULL DEFAULT 0,
    AttemptID      INT NOT NULL,
    StudentID      INT NOT NULL,
    FOREIGN KEY (AttemptID) REFERENCES QuizAttempt(AttemptID),
    FOREIGN KEY (StudentID) REFERENCES Student(StudentID)
);
GO

/* ======================= PART 2: SAMPLE DATA ========================= */
/* Passwords here are fake placeholders. In a real system store a HASH. */

INSERT INTO Department (DepartmentName) VALUES
 (N'Computer Science'),        -- 1
 (N'Information Systems'),     -- 2
 (N'Information Technology');  -- 3

INSERT INTO Instructor (Name, Email, Password, AcademicTitle, DeptID) VALUES
 (N'Dr. Ahmed Ali',  'ahmed.ali@lnu.edu.eg',  'hash_1', N'Professor', 2),  -- 1
 (N'Dr. Mona Adel',  'mona.adel@lnu.edu.eg',  'hash_2', N'Doctor',    1),  -- 2
 (N'Dr. Omar Khaled','omar.khaled@lnu.edu.eg','hash_3', N'Assistant', 3);  -- 3

INSERT INTO Student (Name, Email, Phone, Password, Level, DeptID) VALUES
 (N'Sara Ali',     'sara.ali@student.lnu.edu.eg',     '01000000001', 'hash_a', 2, 2),  -- 1
 (N'Omar Hany',    'omar.hany@student.lnu.edu.eg',    '01000000002', 'hash_b', 2, 2),  -- 2
 (N'Nour Samir',   'nour.samir@student.lnu.edu.eg',   '01000000003', 'hash_c', 2, 2),  -- 3
 (N'Youssef Adel', 'youssef.adel@student.lnu.edu.eg', '01000000004', 'hash_d', 1, 1),  -- 4
 (N'Mai Tarek',    'mai.tarek@student.lnu.edu.eg',    '01000000005', 'hash_e', 3, 3),  -- 5
 (N'Khaled Reda',  'khaled.reda@student.lnu.edu.eg',  '01000000006', 'hash_f', 3, 3);  -- 6

INSERT INTO Course (CourseName, CourseCode, CreditHours, CourseDescription, DeptID, InstructorID) VALUES
 (N'Database Systems',        'IS201', 3, N'Relational databases and SQL',  2, 1),  -- 1
 (N'Programming Fundamentals','CS101', 3, N'Basics of programming',         1, 2),  -- 2
 (N'Computer Networks',       'IT301', 3, N'Network devices and protocols', 3, 3);  -- 3

INSERT INTO Enrollment (EnrollmentDate, StudentID, CourseID) VALUES
 ('2026-10-01', 1, 1), ('2026-10-01', 2, 1), ('2026-10-02', 3, 1),
 ('2026-10-02', 1, 2), ('2026-10-03', 4, 2),
 ('2026-10-03', 5, 3), ('2026-10-04', 6, 3);

INSERT INTO QuestionType (TypeName, CourseID) VALUES
 (N'Multiple Choice', 1),  -- 1
 (N'True/False',      1),  -- 2
 (N'Multiple Choice', 2),  -- 3
 (N'Multiple Choice', 3);  -- 4

INSERT INTO Question (QuestionText, Marks, TypeID) VALUES
 (N'Which key uniquely identifies each row in a table?',   2, 1),  -- 1
 (N'Which SQL command retrieves data from a table?',       2, 1),  -- 2
 (N'A foreign key must reference a primary key.',          1, 2),  -- 3
 (N'Which constraint prevents duplicate values?',          2, 1),  -- 4
 (N'Which loop repeats while a condition is true?',        2, 3),  -- 5
 (N'Which device connects different networks?',            2, 4);  -- 6

INSERT INTO AnswerOption (OptionText, IsCorrect, QuestionID) VALUES
 (N'Primary Key', 1, 1), (N'Foreign Key', 0, 1), (N'Check Constraint', 0, 1), (N'Default Value', 0, 1),  -- 1-4
 (N'SELECT', 1, 2), (N'DELETE', 0, 2), (N'UPDATE', 0, 2), (N'DROP', 0, 2),                                -- 5-8
 (N'True', 1, 3), (N'False', 0, 3),                                                                        -- 9-10
 (N'UNIQUE', 1, 4), (N'CHECK', 0, 4), (N'DEFAULT', 0, 4),                                                  -- 11-13
 (N'while', 1, 5), (N'if', 0, 5), (N'break', 0, 5),                                                        -- 14-16
 (N'Router', 1, 6), (N'Keyboard', 0, 6), (N'Monitor', 0, 6);                                              -- 17-19

INSERT INTO Quiz (TitleSubject, Duration, PassMark, StartTime, EndTime, CourseID, InstructorID) VALUES
 (N'Database Quiz 1',    30, 4, '2026-12-17 09:00', '2026-12-17 11:00', 1, 1),  -- 1
 (N'Programming Quiz 1', 20, 1, '2026-12-17 09:00', '2026-12-17 11:00', 2, 2),  -- 2
 (N'Networks Quiz 1',    15, 1, '2026-12-17 09:00', '2026-12-17 11:00', 3, 3);  -- 3

INSERT INTO QuizQuestion (Marks, qOrder, QuizID, QuestionID) VALUES
 (2, 1, 1, 1), (2, 2, 1, 2), (1, 3, 1, 3), (2, 4, 1, 4),   -- quiz 1 = 7 marks
 (2, 1, 2, 5),                                               -- quiz 2 = 2 marks
 (2, 1, 3, 6);                                               -- quiz 3 = 2 marks

INSERT INTO QuizAttempt (Status, Result, Score, StartTime, SubmissionTime, StudentID, QuizID) VALUES
 ('Graded', 'Pass', 7, '2026-12-17 09:00', '2026-12-17 09:20', 1, 1),  -- 1 Sara
 ('Graded', 'Fail', 3, '2026-12-17 09:00', '2026-12-17 09:25', 2, 1),  -- 2 Omar
 ('Graded', 'Pass', 6, '2026-12-17 09:05', '2026-12-17 09:28', 3, 1),  -- 3 Nour
 ('Graded', 'Pass', 2, '2026-12-17 09:10', '2026-12-17 09:22', 1, 2),  -- 4 Sara (programming)
 ('Graded', 'Fail', 0, '2026-12-17 09:00', '2026-12-17 09:10', 5, 3);  -- 5 Mai

INSERT INTO StudentAnswer (AnswerText, IsCorrect, MarksAwarded, AttemptID, QuestionID, OptionID) VALUES
 (NULL, 1, 2, 1, 1, 1),  (NULL, 1, 2, 1, 2, 5),  (NULL, 1, 1, 1, 3, 9),  (NULL, 1, 2, 1, 4, 11),   -- attempt 1: 7
 (NULL, 1, 2, 2, 1, 1),  (NULL, 0, 0, 2, 2, 6),  (NULL, 1, 1, 2, 3, 9),  (NULL, 0, 0, 2, 4, 12),   -- attempt 2: 3
 (NULL, 1, 2, 3, 1, 1),  (NULL, 1, 2, 3, 2, 5),  (NULL, 0, 0, 3, 3, 10), (NULL, 1, 2, 3, 4, 11),   -- attempt 3: 6
 (NULL, 1, 2, 4, 5, 14),                                                                              -- attempt 4: 2
 (NULL, 0, 0, 5, 6, 18);                                                                              -- attempt 5: 0

INSERT INTO NotificationResult (Message, IsRead, AttemptID, StudentID) VALUES
 (N'Your quiz result is available.', 0, 1, 1),
 (N'Your quiz result is available.', 0, 2, 2),
 (N'Your quiz result is available.', 1, 3, 3),
 (N'Your quiz result is available.', 0, 4, 1),
 (N'Your quiz result is available.', 0, 5, 5);
GO

/* ======================= PART 3: TEST QUERIES ======================== */

SELECT * FROM Department;
SELECT * FROM Student;
SELECT * FROM Instructor;
SELECT * FROM Course;
SELECT * FROM Enrollment;
SELECT * FROM QuestionType;
SELECT * FROM Question;
SELECT * FROM AnswerOption;
SELECT * FROM Quiz;
SELECT * FROM QuizQuestion;
SELECT * FROM QuizAttempt;
SELECT * FROM StudentAnswer;
SELECT * FROM NotificationResult;
GO

/* Student, quiz and result (JOIN of 3 tables) */
SELECT s.Name AS Student, q.TitleSubject AS Quiz, a.Score, a.Result
FROM   QuizAttempt a
JOIN   Student s ON s.StudentID = a.StudentID
JOIN   Quiz    q ON q.QuizID    = a.QuizID
ORDER BY q.QuizID, a.Score DESC;
GO

/* Questions of quiz 1 with their options */
SELECT qq.qOrder, qs.QuestionText, ao.OptionText, ao.IsCorrect
FROM   QuizQuestion qq
JOIN   Question qs     ON qs.QuestionID = qq.QuestionID
JOIN   AnswerOption ao ON ao.QuestionID = qs.QuestionID
WHERE  qq.QuizID = 1
ORDER BY qq.qOrder;
GO

/* Average score per quiz */
SELECT q.TitleSubject, COUNT(*) AS Attempts, AVG(a.Score) AS AvgScore
FROM   QuizAttempt a
JOIN   Quiz q ON q.QuizID = a.QuizID
GROUP BY q.TitleSubject;
GO

/* ======================= PART 4: CONSTRAINT TESTS ====================
   Run each statement ALONE. Each one must FAIL with an error.

-- 1) Duplicate email                       -> UNIQUE (Email)
INSERT INTO Student (Name, Email, Password, Level, DeptID) VALUES (N'Copy', 'sara.ali@student.lnu.edu.eg', 'x', 1, 1);

-- 2) Student in a department that does not exist -> FOREIGN KEY
INSERT INTO Student (Name, Email, Password, Level, DeptID) VALUES (N'Ghost', 'g@x.com', 'x', 1, 99);

-- 3) Level 9                               -> CHECK (Level BETWEEN 1 AND 4)
INSERT INTO Student (Name, Email, Password, Level, DeptID) VALUES (N'Bad', 'b@x.com', 'x', 9, 1);

-- 4) Quiz that ends before it starts       -> CHECK (EndTime > StartTime)
INSERT INTO Quiz (TitleSubject, Duration, PassMark, StartTime, EndTime, CourseID, InstructorID)
VALUES (N'Bad', 30, 1, '2026-12-17 11:00', '2026-12-17 09:00', 1, 1);

-- 5) Negative duration                     -> CHECK (Duration > 0)
INSERT INTO Quiz (TitleSubject, Duration, PassMark, StartTime, EndTime, CourseID, InstructorID)
VALUES (N'Bad', -5, 1, '2026-12-17 09:00', '2026-12-17 11:00', 1, 1);

-- 6) Same student enrolled twice           -> UNIQUE (StudentID, CourseID)
INSERT INTO Enrollment (EnrollmentDate, StudentID, CourseID) VALUES ('2026-10-05', 1, 1);

-- 7) Result other than Pass/Fail           -> CHECK (Result IN ('Pass','Fail'))
UPDATE QuizAttempt SET Result = 'Maybe' WHERE AttemptID = 1;

-- 8) Delete a department that has students -> FOREIGN KEY
DELETE FROM Department WHERE DeptID = 1;

-- 9) Same question twice in one quiz       -> UNIQUE (QuizID, QuestionID)
INSERT INTO QuizQuestion (Marks, qOrder, QuizID, QuestionID) VALUES (1, 9, 1, 1);
   ==================================================================== */

/* ======================= PART 5: OPTIONAL BONUS ======================
   Only present this if you can explain it.                              */

CREATE VIEW vw_StudentResults AS
SELECT s.Name AS StudentName, q.TitleSubject AS QuizTitle, a.Score, q.PassMark, a.Result
FROM   QuizAttempt a
JOIN   Student s ON s.StudentID = a.StudentID
JOIN   Quiz    q ON q.QuizID    = a.QuizID;
GO

/* Grades one attempt automatically. TRANSACTION: marks, score, result and
   notification are all saved together, or nothing is saved.               */
CREATE PROCEDURE sp_GradeAttempt
    @AttemptID INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;

        -- 1) mark every multiple-choice answer
        UPDATE sa
        SET    sa.IsCorrect    = ao.IsCorrect,
               sa.MarksAwarded = CASE WHEN ao.IsCorrect = 1 THEN qq.Marks ELSE 0 END
        FROM   StudentAnswer sa
        JOIN   AnswerOption ao ON ao.OptionID = sa.OptionID
        JOIN   QuizAttempt  a  ON a.AttemptID = sa.AttemptID
        JOIN   QuizQuestion qq ON qq.QuizID = a.QuizID AND qq.QuestionID = sa.QuestionID
        WHERE  sa.AttemptID = @AttemptID;

        -- 2) total score, pass/fail, status
        UPDATE a
        SET    a.Score          = t.Total,
               a.Result         = CASE WHEN t.Total >= q.PassMark THEN 'Pass' ELSE 'Fail' END,
               a.Status         = 'Graded',
               a.SubmissionTime = ISNULL(a.SubmissionTime, GETDATE())
        FROM   QuizAttempt a
        JOIN   Quiz q ON q.QuizID = a.QuizID
        CROSS APPLY (SELECT ISNULL(SUM(MarksAwarded), 0) AS Total
                     FROM   StudentAnswer
                     WHERE  AttemptID = a.AttemptID) t
        WHERE  a.AttemptID = @AttemptID;

        -- 3) notify the student
        INSERT INTO NotificationResult (Message, AttemptID, StudentID)
        SELECT N'Your quiz result is available.', AttemptID, StudentID
        FROM   QuizAttempt
        WHERE  AttemptID = @AttemptID;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO

-- try it:   EXEC sp_GradeAttempt @AttemptID = 2;   SELECT * FROM vw_StudentResults;
