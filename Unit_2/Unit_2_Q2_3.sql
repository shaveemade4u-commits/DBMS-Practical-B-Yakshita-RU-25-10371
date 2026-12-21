-- Name: B Yakshita
-- ERP Number: RU-25-10371
-- Unit: 2
-- Question: Q2.3
-- Practical Title: Relational Algebra Query Workbench
-- Database: PostgreSQL

-- OBJECTIVE:
-- Implement relational-algebra operations using SQL and show intermediate
-- results for selection, projection, joins, difference and set operations.

DROP SCHEMA IF EXISTS u2_algebra CASCADE;
CREATE SCHEMA u2_algebra;
SET search_path TO u2_algebra;

CREATE TABLE department (
    dept_id INTEGER PRIMARY KEY,
    dept_name VARCHAR(60) NOT NULL
);
CREATE TABLE student (
    student_id INTEGER PRIMARY KEY,
    name VARCHAR(80) NOT NULL,
    dept_id INTEGER NOT NULL REFERENCES department(dept_id)
);
CREATE TABLE course (
    course_id INTEGER PRIMARY KEY,
    title VARCHAR(80) NOT NULL,
    dept_id INTEGER NOT NULL REFERENCES department(dept_id)
);
CREATE TABLE enrollment (
    student_id INTEGER REFERENCES student(student_id),
    course_id INTEGER REFERENCES course(course_id),
    grade CHAR(1),
    PRIMARY KEY (student_id, course_id)
);

INSERT INTO department VALUES (1, 'Computer Science'), (2, 'Mathematics');
INSERT INTO student VALUES
(1, 'Asha', 1), (2, 'Ravi', 1), (3, 'Neha', 2), (4, 'Dev', 1);
INSERT INTO course VALUES
(101, 'DBMS', 1), (102, 'Python', 1), (201, 'Discrete Maths', 2);
INSERT INTO enrollment VALUES
(1,101,'A'), (1,102,'B'), (2,101,'B'), (3,201,'A'), (4,101,'C');

-- 1. Selection: students belonging to Computer Science.
-- Relational algebra: sigma dept_name='Computer Science' (STUDENT join DEPARTMENT)
SELECT s.student_id, s.name
FROM student s JOIN department d ON d.dept_id = s.dept_id
WHERE d.dept_name = 'Computer Science'
ORDER BY s.student_id;

-- 2. Projection: list only student names (duplicates removed by DISTINCT).
SELECT DISTINCT name FROM student ORDER BY name;

-- 3. Join: students enrolled in DBMS.
SELECT s.student_id, s.name, c.title, e.grade
FROM enrollment e
JOIN student s ON s.student_id = e.student_id
JOIN course c ON c.course_id = e.course_id
WHERE c.title = 'DBMS'
ORDER BY s.student_id;

-- 4. Courses with no enrolments (set difference).
SELECT c.course_id, c.title
FROM course c
WHERE NOT EXISTS (
    SELECT 1 FROM enrollment e WHERE e.course_id = c.course_id
);

-- 5. Students enrolled in every course offered by Mathematics.
SELECT s.student_id, s.name
FROM student s
WHERE NOT EXISTS (
    SELECT 1 FROM course c
    WHERE c.dept_id = 2
      AND NOT EXISTS (
          SELECT 1 FROM enrollment e
          WHERE e.student_id = s.student_id AND e.course_id = c.course_id
      )
)
ORDER BY s.student_id;

-- 6. Students enrolled in either DBMS or Python (union semantics).
SELECT s.student_id, s.name
FROM student s
JOIN enrollment e ON e.student_id = s.student_id
JOIN course c ON c.course_id = e.course_id
WHERE c.course_id IN (101, 102)
GROUP BY s.student_id, s.name
ORDER BY s.student_id;

-- INTERMEDIATE RESULT: all student-course pairs.
SELECT s.name, c.title
FROM enrollment e
JOIN student s ON s.student_id = e.student_id
JOIN course c ON c.course_id = e.course_id
ORDER BY s.name, c.title;
