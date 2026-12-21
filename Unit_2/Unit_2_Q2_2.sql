-- Name: B Yakshita
-- ERP Number: RU-25-10371
-- Unit: 2
-- Question: Q2.2
-- Practical Title: Relational Model, Keys & Integrity Constraints
-- Database: PostgreSQL

-- OBJECTIVE:
-- Design an online examination relational database and demonstrate keys
-- plus domain, entity and referential integrity constraints.

DROP SCHEMA IF EXISTS u2_exam CASCADE;
CREATE SCHEMA u2_exam;
SET search_path TO u2_exam;

CREATE TABLE student (
    student_id INTEGER PRIMARY KEY,
    email VARCHAR(120) NOT NULL UNIQUE,
    full_name VARCHAR(100) NOT NULL
);

CREATE TABLE subject (
    subject_id INTEGER PRIMARY KEY,
    subject_code VARCHAR(12) NOT NULL UNIQUE,
    subject_name VARCHAR(80) NOT NULL
);

CREATE TABLE exam (
    exam_id INTEGER PRIMARY KEY,
    subject_id INTEGER NOT NULL REFERENCES subject(subject_id),
    exam_date DATE NOT NULL,
    max_marks INTEGER NOT NULL CHECK (max_marks > 0)
);

CREATE TABLE question (
    question_id INTEGER PRIMARY KEY,
    exam_id INTEGER NOT NULL REFERENCES exam(exam_id) ON DELETE CASCADE,
    question_text TEXT NOT NULL,
    marks INTEGER NOT NULL CHECK (marks > 0),
    question_number INTEGER NOT NULL,
    UNIQUE (exam_id, question_number)
);

CREATE TABLE student_response (
    student_id INTEGER NOT NULL REFERENCES student(student_id),
    question_id INTEGER NOT NULL REFERENCES question(question_id),
    answer_text TEXT,
    marks_awarded NUMERIC(5,2) CHECK (marks_awarded >= 0),
    PRIMARY KEY (student_id, question_id)
);

INSERT INTO student VALUES
(1, 'isha@example.edu', 'Isha Nair'),
(2, 'arjun@example.edu', 'Arjun Mehta');

INSERT INTO subject VALUES
(10, 'DBMS', 'Database Management Systems'),
(20, 'PY', 'Python Programming');

INSERT INTO exam VALUES
(100, 10, '2026-12-20', 100),
(200, 20, '2026-12-21', 100);

INSERT INTO question VALUES
(1001, 100, 'Define a primary key.', 5, 1),
(1002, 100, 'Explain referential integrity.', 5, 2),
(2001, 200, 'What is a Python tuple?', 5, 1);

INSERT INTO student_response VALUES
(1, 1001, 'A key that uniquely identifies each row.', 5),
(1, 1002, 'It keeps foreign-key references valid.', 4),
(2, 2001, 'An immutable ordered collection.', 5);

-- KEY IDENTIFICATION:
-- Student: student_id is the primary key; email is an alternate candidate key.
-- Subject: subject_id is primary; subject_code is an alternate candidate key.
-- Exam: exam_id is primary.
-- Question: question_id is primary; (exam_id, question_number) is candidate key.
-- Student_Response: (student_id, question_id) is a composite primary key.
-- A super key is any attribute set containing a candidate key.

-- DOMAIN INTEGRITY: CHECK, NOT NULL and data types restrict allowed values.
-- ENTITY INTEGRITY: primary-key values must be unique and not null.
-- REFERENTIAL INTEGRITY: foreign keys must reference existing parent rows.

SELECT * FROM student ORDER BY student_id;
SELECT * FROM subject ORDER BY subject_id;
SELECT * FROM exam ORDER BY exam_id;
SELECT * FROM student_response ORDER BY student_id, question_id;

-- INVALID CASE 1: duplicate primary key. Expected to be rejected.
-- Uncomment and run separately to observe the error:
--INSERT INTO student VALUES (1, 'duplicate@example.edu', 'Duplicate Student');

-- INVALID CASE 2: foreign key points to a student that does not exist.
-- Uncomment and run separately to observe the error:
-- INSERT INTO student_response VALUES (999, 1001, 'Invalid student', 2);

-- INVALID CASE 3: negative marks violate the CHECK constraint.
-- Uncomment and run separately to observe the error:
-- INSERT INTO student_response VALUES (2, 1001, 'Bad marks', -3);
