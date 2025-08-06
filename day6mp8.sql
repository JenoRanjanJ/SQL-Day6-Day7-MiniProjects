-- Create and use new database
CREATE DATABASE IF NOT EXISTS online_learning_db;
USE online_learning_db;

-- Drop tables if they already exist
DROP TABLE IF EXISTS completions;
DROP TABLE IF EXISTS enrollments;
DROP TABLE IF EXISTS courses;
DROP TABLE IF EXISTS instructors;
DROP TABLE IF EXISTS users;

-- 1. Create normalized tables (3NF)

CREATE TABLE users (
    user_id INT PRIMARY KEY,
    full_name VARCHAR(100),
    email VARCHAR(100),
    join_date DATE
);

CREATE TABLE instructors (
    instructor_id INT PRIMARY KEY,
    full_name VARCHAR(100),
    bio TEXT
);

CREATE TABLE courses (
    course_id INT PRIMARY KEY,
    course_name VARCHAR(100),
    description TEXT,
    instructor_id INT,
    creation_date DATE,
    FOREIGN KEY (instructor_id) REFERENCES instructors(instructor_id)
);

CREATE TABLE enrollments (
    enrollment_id INT PRIMARY KEY,
    user_id INT,
    course_id INT,
    enrollment_date DATE,
    FOREIGN KEY (user_id) REFERENCES users(user_id),
    FOREIGN KEY (course_id) REFERENCES courses(course_id)
);

CREATE TABLE completions (
    completion_id INT PRIMARY KEY,
    user_id INT,
    course_id INT,
    completion_date DATE,
    score DECIMAL(5,2),
    FOREIGN KEY (user_id) REFERENCES users(user_id),
    FOREIGN KEY (course_id) REFERENCES courses(course_id)
);

-- 2. Insert sample data

INSERT INTO users VALUES 
(1, 'Aarav Mehta', 'aarav@example.com', '2024-01-01'),
(2, 'Sana Gupta', 'sana@example.com', '2024-02-15'),
(3, 'Rohan Das', 'rohan@example.com', '2024-03-10');

INSERT INTO instructors VALUES 
(1, 'Dr. Neha Joshi', 'Expert in Data Science'),
(2, 'Prof. Karan Malhotra', 'Web development specialist');

INSERT INTO courses VALUES 
(1, 'Data Science 101', 'Intro to DS', 1, '2024-01-20'),
(2, 'Web Dev Basics', 'HTML, CSS, JS', 2, '2024-02-10'),
(3, 'Advanced Python', 'OOPs, modules, frameworks', 1, '2024-03-01');

INSERT INTO enrollments VALUES 
(1, 1, 1, '2024-02-01'),
(2, 1, 2, '2024-02-10'),
(3, 2, 1, '2024-03-01'),
(4, 2, 3, '2024-03-05'),
(5, 3, 2, '2024-04-01');

INSERT INTO completions VALUES 
(1, 1, 1, '2024-03-01', 92.5),
(2, 1, 2, '2024-04-01', 85.0),
(3, 2, 1, '2024-04-05', 78.0),
(4, 2, 3, '2024-05-01', 88.0),
(5, 1, 3, '2024-06-01', 91.0);

-- 3. Indexes

CREATE INDEX idx_course_id ON courses(course_id);
CREATE INDEX idx_user_id ON users(user_id);
CREATE INDEX idx_completion_date ON completions(completion_date);

-- 4. EXPLAIN for course completion report

EXPLAIN
SELECT 
    u.full_name,
    c.course_name,
    cp.completion_date,
    cp.score
FROM completions cp
JOIN users u ON cp.user_id = u.user_id
JOIN courses c ON cp.course_id = c.course_id
WHERE cp.completion_date >= '2024-04-01';

-- 5. Subquery: Users who completed more than 3 courses

SELECT 
    u.user_id,
    u.full_name,
    COUNT(*) AS completed_courses
FROM completions c
JOIN users u ON c.user_id = u.user_id
GROUP BY c.user_id
HAVING COUNT(*) > 3;

-- 6. Denormalized leaderboard table

CREATE TABLE leaderboard (
    user_id INT,
    full_name VARCHAR(100),
    completed_courses INT,
    avg_score DECIMAL(5,2)
);

-- Populate leaderboard table

INSERT INTO leaderboard (user_id, full_name, completed_courses, avg_score)
SELECT 
    u.user_id,
    u.full_name,
    COUNT(c.completion_id),
    AVG(c.score)
FROM completions c
JOIN users u ON c.user_id = u.user_id
GROUP BY u.user_id;

-- 7. LIMIT: Top 5 trending courses (by completions)

SELECT 
    co.course_id,
    c.course_name,
    COUNT(co.completion_id) AS total_completions
FROM completions co
JOIN courses c ON co.course_id = c.course_id
GROUP BY co.course_id
ORDER BY total_completions DESC
LIMIT 5;
