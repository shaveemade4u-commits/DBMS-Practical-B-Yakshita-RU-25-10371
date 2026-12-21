-- Name: B Yakshita
-- ERP Number: RU-25-10371
-- Unit: 4
-- Question: Q4.1
-- Practical Title: Functional Dependency & Candidate-Key Analyzer
-- Database: PostgreSQL

-- OBJECTIVE:
-- Define functional dependencies, calculate attribute closures, identify
-- candidate/primary/super keys, and explain partial and transitive dependencies.

-- Relation:
-- UNIVERSITY_RECORD(Student_ID, Student_Name, Dept_ID, Dept_Name,
--                   Course_ID, Course_Name, Faculty_ID, Faculty_Name, Grade)
--
-- Assumed realistic functional dependencies:
-- Student_ID -> Student_Name, Dept_ID
-- Dept_ID -> Dept_Name
-- Course_ID -> Course_Name, Faculty_ID
-- Faculty_ID -> Faculty_Name
-- (Student_ID, Course_ID) -> Grade
--
-- Candidate key: (Student_ID, Course_ID)
-- Primary key selected: (Student_ID, Course_ID)
-- Super keys: candidate key plus any additional attributes.
-- Partial dependencies: Student_ID -> Student_Name, Dept_ID;
--                      Course_ID -> Course_Name, Faculty_ID.
-- Transitive dependencies: Student_ID -> Dept_ID -> Dept_Name;
--                          Course_ID -> Faculty_ID -> Faculty_Name.
--
-- Closure calculation:
-- (Student_ID, Course_ID)+
-- = {Student_ID, Course_ID}
-- add Student_Name, Dept_ID, Dept_Name
-- add Course_Name, Faculty_ID, Faculty_Name
-- add Grade
-- Therefore closure contains all attributes and the pair is a super key.
-- Neither Student_ID nor Course_ID alone determines all attributes, so the
-- pair is minimal and is a candidate key.

DROP SCHEMA IF EXISTS u4_fd CASCADE;
CREATE SCHEMA u4_fd;
SET search_path TO u4_fd;

CREATE TABLE university_record (
    student_id INTEGER NOT NULL,
    student_name VARCHAR(80) NOT NULL,
    dept_id INTEGER NOT NULL,
    dept_name VARCHAR(80) NOT NULL,
    course_id INTEGER NOT NULL,
    course_name VARCHAR(80) NOT NULL,
    faculty_id INTEGER NOT NULL,
    faculty_name VARCHAR(80) NOT NULL,
    grade CHAR(1) CHECK (grade IN ('A','B','C','D','F')),
    PRIMARY KEY (student_id, course_id)
);

INSERT INTO university_record VALUES
(1,'Asha',10,'Computer Science',101,'DBMS',501,'Dr Rao','A'),
(1,'Asha',10,'Computer Science',102,'Python',502,'Dr Sen','B'),
(2,'Ravi',10,'Computer Science',101,'DBMS',501,'Dr Rao','B'),
(3,'Neha',20,'Mathematics',201,'Discrete Maths',503,'Dr Das','A');

-- Show the sample relation.
SELECT * FROM university_record ORDER BY student_id, course_id;

-- Verify that the composite key uniquely identifies each record.
SELECT student_id, course_id, COUNT(*) AS occurrences
FROM university_record
GROUP BY student_id, course_id
HAVING COUNT(*) > 1;
-- Expected: zero rows, because the primary key prevents duplicates.

-- Demonstrate that student_id alone is not unique in this relation.
SELECT student_id, COUNT(*) AS course_count
FROM university_record
GROUP BY student_id
HAVING COUNT(*) > 1;
