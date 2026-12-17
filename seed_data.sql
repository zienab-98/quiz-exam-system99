USE QuizExaminationSystem;
GO

INSERT INTO department (dept_name)
VALUES
('Computer Science'),
('Information Systems'),
('Information Technology'),
('Software Engineering'),
('Artificial Intelligence'),
('Cyber Security'),
('Computer Networks'),
('Data Science'),
('Accounting'),
('Business Administration'),
('Marketing'),
('Management'),
('Economics'),
('Mathematics'),
('Physics'),
('Chemistry'),
('Biology'),
('English'),
('Law'),
('Media');
GO

INSERT INTO instructor
(full_name, email, password, academic_title, dept_id)
VALUES
('Ahmed Ali','ahmed1@example.com','pass123','Professor',1),
('Mohamed Hassan','mohamed2@example.com','pass123','Doctor',2),
('Sara Mahmoud','sara3@example.com','pass123','Doctor',3),
('Omar Khaled','omar4@example.com','pass123','Assistant',4),
('Mona Adel','mona5@example.com','pass123','Professor',5),
('Ali Samir','ali6@example.com','pass123','Doctor',6),
('Nour Hany','nour7@example.com','pass123','Assistant',7),
('Youssef Tarek','youssef8@example.com','pass123','Doctor',8),
('Salma Ashraf','salma9@example.com','pass123','Professor',9),
('Hassan Ibrahim','hassan10@example.com','pass123','Doctor',10),
('Basant Benyamen','mai11@example.com','pass123','Assistant',11),
('Khaled Mostafa','khaled12@example.com','pass123','Doctor',12),
('Amira Sameh','amira13@example.com','pass123','Professor',13),
('Tamer Wael','tamer14@example.com','pass123','Doctor',14),
('Heba Nabil','heba15@example.com','pass123','Assistant',15),
('Karim Adel','karim16@example.com','pass123','Doctor',16),
('Dina Fathy','dina17@example.com','pass123','Professor',17),
('Mahmoud Reda','mahmoud18@example.com','pass123','Doctor',18),
('Rania Emad','rania19@example.com','pass123','Assistant',19),
('Mostafa Amin','mostafa20@example.com','pass123','Doctor',20);
GO

INSERT INTO student
(full_name, email, password, phone, level_no, dept_id)
VALUES
('Student One','student1@example.com','pass123','01000000001',1,1),
('Student Two','student2@example.com','pass123','01000000002',2,2),
('Student Three','student3@example.com','pass123','01000000003',3,3),
('Student Four','student4@example.com','pass123','01000000004',4,4),
('Student Five','student5@example.com','pass123','01000000005',1,5),
('Student Six','student6@example.com','pass123','01000000006',2,6),
('Student Seven','student7@example.com','pass123','01000000007',3,7),
('Student Eight','student8@example.com','pass123','01000000008',4,8),
('Student Nine','student9@example.com','pass123','01000000009',1,9),
('Student Ten','student10@example.com','pass123','01000000010',2,10),
('Student Eleven','student11@example.com','pass123','01000000011',3,11),
('Student Twelve','student12@example.com','pass123','01000000012',4,12),
('Student Thirteen','student13@example.com','pass123','01000000013',1,13),
('Student Fourteen','student14@example.com','pass123','01000000014',2,14),
('Student Fifteen','student15@example.com','pass123','01000000015',3,15),
('Student Sixteen','student16@example.com','pass123','01000000016',4,16),
('Student Seventeen','student17@example.com','pass123','01000000017',1,17),
('Student Eighteen','student18@example.com','pass123','01000000018',2,18),
('Student Nineteen','student19@example.com','pass123','01000000019',3,19),
('Student Twenty','student20@example.com','pass123','01000000020',4,20);
GO

INSERT INTO question_type (type_name)
VALUES
('Multiple Choice'),
('True/False'),
('Short Answer');
GO

INSERT INTO course
(course_code, course_name, credit_hours, dept_id, instructor_id)
VALUES
('CS101','Programming',3,1,1),
('IS102','Database Systems',3,2,2),
('IT103','Computer Networks',3,3,3),
('SE104','Software Engineering',3,4,4),
('AI105','Artificial Intelligence',3,5,5),
('CY106','Cyber Security',3,6,6),
('CN107','Network Design',3,7,7),
('DS108','Data Analysis',3,8,8),
('AC109','Accounting Basics',3,9,9),
('BA110','Business Management',3,10,10),
('MK111','Marketing Basics',3,11,11),
('MG112','Management Skills',3,12,12),
('EC113','Economics',3,13,13),
('MA114','Mathematics',3,14,14),
('PH115','Physics',3,15,15),
('CH116','Chemistry',3,16,16),
('BI117','Biology',3,17,17),
('EN118','English Language',3,18,18),
('LW119','Introduction to Law',3,19,19),
('ME120','Media Studies',3,20,20);
GO

INSERT INTO enrollment
(student_id, course_id, semester)
VALUES
(1,1,'Fall 2026'),
(2,2,'Fall 2026'),
(3,3,'Fall 2026'),
(4,4,'Fall 2026'),
(5,5,'Fall 2026'),
(6,6,'Fall 2026'),
(7,7,'Fall 2026'),
(8,8,'Fall 2026'),
(9,9,'Fall 2026'),
(10,10,'Fall 2026'),
(11,11,'Fall 2026'),
(12,12,'Fall 2026'),
(13,13,'Fall 2026'),
(14,14,'Fall 2026'),
(15,15,'Fall 2026'),
(16,16,'Fall 2026'),
(17,17,'Fall 2026'),
(18,18,'Fall 2026'),
(19,19,'Fall 2026'),
(20,20,'Fall 2026');
GO

INSERT INTO question
(course_id, type_id, question_text, difficulty, created_by)
VALUES
(1,1,'Which language is used for SQL Server queries?','Easy',1),
(2,1,'Which command retrieves data from a table?','Easy',2),
(3,1,'Which device connects different networks?','Easy',3),
(4,1,'What does SDLC stand for?','Medium',4),
(5,1,'Which field is related to AI?','Easy',5),
(6,2,'A strong password improves security.','Easy',6),
(7,2,'A router connects different networks.','Easy',7),
(8,2,'Data analysis helps understand information.','Easy',8),
(9,2,'Assets are part of accounting.','Easy',9),
(10,2,'Planning is a management function.','Easy',10),
(11,3,'What do we call the activity of promoting and selling products?','Easy',11),
(12,3,'What do we call planning, organizing, directing and controlling work?','Easy',12),
(13,3,'Which science studies how scarce resources are used?','Easy',13),
(14,3,'What do we call a mathematical statement that two expressions are equal?','Easy',14),
(15,3,'What is the name of a push or pull on an object?','Easy',15),
(16,3,'What do we call the process that turns substances into new substances?','Easy',16),
(17,3,'What is the basic unit of life?','Easy',17),
(18,3,'What do we call sharing information between people?','Easy',18),
(19,3,'What do we call a system of rules enforced by the state?','Easy',19),
(20,3,'What do we call TV, radio and newspapers together?','Easy',20);
GO

INSERT INTO quiz
(course_id, instructor_id, title, start_time, end_time, duration_min, pass_mark, is_published)
VALUES
(1,1,'Programming Quiz','2026-12-01 09:00','2026-12-01 11:00',30,3,1),
(2,2,'Database Quiz','2026-12-01 09:00','2026-12-01 11:00',30,3,1),
(3,3,'Networks Quiz','2026-12-01 09:00','2026-12-01 11:00',30,3,1),
(4,4,'Software Quiz','2026-12-01 09:00','2026-12-01 11:00',30,3,1),
(5,5,'AI Quiz','2026-12-01 09:00','2026-12-01 11:00',30,3,1),
(6,6,'Security Quiz','2026-12-01 09:00','2026-12-01 11:00',30,3,1),
(7,7,'Network Design Quiz','2026-12-01 09:00','2026-12-01 11:00',30,3,1),
(8,8,'Data Analysis Quiz','2026-12-01 09:00','2026-12-01 11:00',30,3,1),
(9,9,'Accounting Quiz','2026-12-01 09:00','2026-12-01 11:00',30,3,1),
(10,10,'Business Quiz','2026-12-01 09:00','2026-12-01 11:00',30,3,1),
(11,11,'Marketing Quiz','2026-12-01 09:00','2026-12-01 11:00',30,3,1),
(12,12,'Management Quiz','2026-12-01 09:00','2026-12-01 11:00',30,3,1),
(13,13,'Economics Quiz','2026-12-01 09:00','2026-12-01 11:00',30,3,1),
(14,14,'Math Quiz','2026-12-01 09:00','2026-12-01 11:00',30,3,1),
(15,15,'Physics Quiz','2026-12-01 09:00','2026-12-01 11:00',30,3,1),
(16,16,'Chemistry Quiz','2026-12-01 09:00','2026-12-01 11:00',30,3,1),
(17,17,'Biology Quiz','2026-12-01 09:00','2026-12-01 11:00',30,3,1),
(18,18,'English Quiz','2026-12-01 09:00','2026-12-01 11:00',30,3,1),
(19,19,'Law Quiz','2026-12-01 09:00','2026-12-01 11:00',30,3,1),
(20,20,'Media Quiz','2026-12-01 09:00','2026-12-01 11:00',30,3,1);
GO

INSERT INTO quiz_question
(quiz_id, question_id, marks, q_order)
VALUES
(1,1,5,1),
(2,2,5,1),
(3,3,5,1),
(4,4,5,1),
(5,5,5,1),
(6,6,5,1),
(7,7,5,1),
(8,8,5,1),
(9,9,5,1),
(10,10,5,1),
(11,11,5,1),
(12,12,5,1),
(13,13,5,1),
(14,14,5,1),
(15,15,5,1),
(16,16,5,1),
(17,17,5,1),
(18,18,5,1),
(19,19,5,1),
(20,20,5,1);
GO

INSERT INTO answer_option
(question_id, option_text, is_correct)
VALUES
(1,'T-SQL',1),
(1,'HTML',0),
(1,'CSS',0),
(1,'XML',0),
(2,'SELECT',1),
(2,'DELETE',0),
(2,'UPDATE',0),
(2,'DROP',0),
(3,'Router',1),
(3,'Keyboard',0),
(3,'Monitor',0),
(3,'Printer',0),
(4,'Software Development Life Cycle',1),
(4,'System Data Link Control',0),
(4,'Simple Design Language Code',0),
(4,'Software Data List',0),
(5,'Machine Learning',1),
(5,'Painting',0),
(5,'Cooking',0),
(5,'Sewing',0),
(6,'True',1),
(6,'False',0),
(7,'True',1),
(7,'False',0),
(8,'True',1),
(8,'False',0),
(9,'True',1),
(9,'False',0),
(10,'True',1),
(10,'False',0),
(11,'Marketing',1),
(12,'Management',1),
(13,'Economics',1),
(14,'Equation',1),
(15,'Force',1),
(16,'Chemical reaction',1),
(17,'Cell',1),
(18,'Communication',1),
(19,'Law',1),
(20,'Mass media',1);
GO

INSERT INTO quiz_attempt
(quiz_id, student_id, started_at, submitted_at, score, status)
VALUES
(1,1,'2026-12-01 09:00','2026-12-01 09:20',5,'Graded'),
(2,2,'2026-12-01 09:00','2026-12-01 09:20',5,'Graded'),
(3,3,'2026-12-01 09:00','2026-12-01 09:20',5,'Graded'),
(4,4,'2026-12-01 09:00','2026-12-01 09:20',5,'Graded'),
(5,5,'2026-12-01 09:00','2026-12-01 09:20',5,'Graded'),
(6,6,'2026-12-01 09:00','2026-12-01 09:20',5,'Graded'),
(7,7,'2026-12-01 09:00','2026-12-01 09:20',5,'Graded'),
(8,8,'2026-12-01 09:00','2026-12-01 09:20',5,'Graded'),
(9,9,'2026-12-01 09:00','2026-12-01 09:20',5,'Graded'),
(10,10,'2026-12-01 09:00','2026-12-01 09:20',5,'Graded'),
(11,11,'2026-12-01 09:00','2026-12-01 09:20',5,'Graded'),
(12,12,'2026-12-01 09:00','2026-12-01 09:20',5,'Graded'),
(13,13,'2026-12-01 09:00','2026-12-01 09:20',5,'Graded'),
(14,14,'2026-12-01 09:00','2026-12-01 09:20',5,'Graded'),
(15,15,'2026-12-01 09:00','2026-12-01 09:20',5,'Graded'),
(16,16,'2026-12-01 09:00','2026-12-01 09:20',5,'Graded'),
(17,17,'2026-12-01 09:00','2026-12-01 09:20',5,'Graded'),
(18,18,'2026-12-01 09:00','2026-12-01 09:20',5,'Graded'),
(19,19,'2026-12-01 09:00','2026-12-01 09:20',5,'Graded'),
(20,20,'2026-12-01 09:00','2026-12-01 09:20',5,'Graded');
GO

INSERT INTO student_answer
(attempt_id, question_id, option_id, answer_text, is_correct, marks_awarded)
VALUES
(1,1,1,NULL,1,5),
(2,2,5,NULL,1,5),
(3,3,9,NULL,1,5),
(4,4,13,NULL,1,5),
(5,5,17,NULL,1,5),
(6,6,21,NULL,1,5),
(7,7,23,NULL,1,5),
(8,8,25,NULL,1,5),
(9,9,27,NULL,1,5),
(10,10,29,NULL,1,5),
(11,11,NULL,'Marketing',1,5),
(12,12,NULL,'Management',1,5),
(13,13,NULL,'Economics',1,5),
(14,14,NULL,'Equation',1,5),
(15,15,NULL,'Force',1,5),
(16,16,NULL,'Chemical reaction',1,5),
(17,17,NULL,'Cell',1,5),
(18,18,NULL,'Communication',1,5),
(19,19,NULL,'Law',1,5),
(20,20,NULL,'Mass media',1,5);
GO

INSERT INTO notification
(student_id, attempt_id, message, is_read)
VALUES
(1,1,'Your quiz result is available.',0),
(2,2,'Your quiz result is available.',0),
(3,3,'Your quiz result is available.',0),
(4,4,'Your quiz result is available.',0),
(5,5,'Your quiz result is available.',0),
(6,6,'Your quiz result is available.',0),
(7,7,'Your quiz result is available.',0),
(8,8,'Your quiz result is available.',0),
(9,9,'Your quiz result is available.',0),
(10,10,'Your quiz result is available.',0),
(11,11,'Your quiz result is available.',0),
(12,12,'Your quiz result is available.',0),
(13,13,'Your quiz result is available.',0),
(14,14,'Your quiz result is available.',0),
(15,15,'Your quiz result is available.',0),
(16,16,'Your quiz result is available.',0),
(17,17,'Your quiz result is available.',0),
(18,18,'Your quiz result is available.',0),
(19,19,'Your quiz result is available.',0),
(20,20,'Your quiz result is available.',0);
GO

SELECT 'department' AS TableName, COUNT(*) AS TotalRows FROM department
UNION ALL
SELECT 'instructor', COUNT(*) FROM instructor
UNION ALL
SELECT 'student', COUNT(*) FROM student
UNION ALL
SELECT 'course', COUNT(*) FROM course
UNION ALL
SELECT 'enrollment', COUNT(*) FROM enrollment
UNION ALL
SELECT 'question_type', COUNT(*) FROM question_type
UNION ALL
SELECT 'question', COUNT(*) FROM question
UNION ALL
SELECT 'quiz', COUNT(*) FROM quiz
UNION ALL
SELECT 'quiz_question', COUNT(*) FROM quiz_question
UNION ALL
SELECT 'answer_option', COUNT(*) FROM answer_option
UNION ALL
SELECT 'quiz_attempt', COUNT(*) FROM quiz_attempt
UNION ALL
SELECT 'student_answer', COUNT(*) FROM student_answer
UNION ALL
SELECT 'notification', COUNT(*) FROM notification;
GO