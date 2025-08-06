-- Create and select new database
CREATE DATABASE IF NOT EXISTS university_registration_db;
USE university_registration_db;

-- Drop existing tables
DROP TABLE IF EXISTS student_performance_summary;
DROP TABLE IF EXISTS enrollments;
DROP TABLE IF EXISTS courses;
DROP TABLE IF EXISTS students;
DROP TABLE IF EXISTS faculty;
DROP TABLE IF EXISTS departments;

-- Create tables in 3NF

CREATE TABLE departments (
    department_id INT PRIMARY KEY,
    department_name VARCHAR(100)
);

CREATE TABLE faculty (
    faculty_id INT PRIMARY KEY,
    name VARCHAR(100),
    department_id INT,
    FOREIGN KEY (department_id) REFERENCES departments(department_id)
);

CREATE TABLE students (
    student_id INT PRIMARY KEY,
    name VARCHAR(100),
    dob DATE,
    gender VARCHAR(10)
);

CREATE TABLE courses (
    course_id INT PRIMARY KEY,
    course_name VARCHAR(100),
    department_id INT,
    faculty_id INT,
    credits INT,
    FOREIGN KEY (department_id) REFERENCES departments(department_id),
    FOREIGN KEY (faculty_id) REFERENCES faculty(faculty_id)
);

CREATE TABLE enrollments (
    enrollment_id INT PRIMARY KEY,
    student_id INT,
    course_id INT,
    grade VARCHAR(2),
    FOREIGN KEY (student_id) REFERENCES students(student_id),
    FOREIGN KEY (course_id) REFERENCES courses(course_id)
);

-- Sample Data

INSERT INTO departments VALUES 
(1, 'Computer Science'),
(2, 'Mathematics');

INSERT INTO faculty VALUES 
(1, 'Dr. Alan Turing', 1),
(2, 'Dr. Ada Lovelace', 2);

INSERT INTO students VALUES 
(1, 'John Doe', '2001-01-15', 'Male'),
(2, 'Jane Smith', '2000-08-25', 'Female'),
(3, 'Emily Johnson', '2002-03-10', 'Female');

INSERT INTO courses VALUES 
(101, 'Data Structures', 1, 1, 4),
(102, 'Algorithms', 1, 1, 4),
(103, 'Calculus', 2, 2, 3),
(104, 'Linear Algebra', 2, 2, 3),
(105, 'Computer Networks', 1, 1, 3);

INSERT INTO enrollments VALUES 
(1, 1, 101, 'A'),
(2, 1, 102, 'B'),
(3, 1, 103, 'A'),
(4, 1, 104, 'A'),
(5, 2, 101, 'B'),
(6, 2, 103, 'B'),
(7, 3, 104, 'A'),
(8, 3, 105, 'A');

-- Indexes

CREATE INDEX idx_enrollments_student ON enrollments(student_id);
CREATE INDEX idx_enrollments_course ON enrollments(course_id);
CREATE INDEX idx_courses_faculty ON courses(faculty_id);

-- EXPLAIN analysis of joins for performance reports

EXPLAIN
SELECT 
    s.student_id, s.name, c.course_name, e.grade
FROM 
    students s
JOIN enrollments e ON s.student_id = e.student_id
JOIN courses c ON e.course_id = c.course_id;

-- Subquery: Students enrolled in more than 3 courses

SELECT student_id, name
FROM students
WHERE student_id IN (
    SELECT student_id
    FROM enrollments
    GROUP BY student_id
    HAVING COUNT(course_id) > 3
);

-- Denormalized student performance summary

CREATE TABLE student_performance_summary AS
SELECT 
    s.student_id,
    s.name,
    COUNT(e.course_id) AS total_courses,
    SUM(c.credits) AS total_credits,
    GROUP_CONCAT(CONCAT(c.course_name, '(', e.grade, ')') SEPARATOR ', ') AS course_details
FROM 
    students s
JOIN enrollments e ON s.student_id = e.student_id
JOIN courses c ON e.course_id = c.course_id
GROUP BY s.student_id, s.name;

-- Paginated course list (first page)

SELECT * FROM courses
ORDER BY course_name
LIMIT 10 OFFSET 0;
