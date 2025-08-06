-- Create and use new database
CREATE DATABASE IF NOT EXISTS gym_management_db;
USE gym_management_db;

-- Drop tables if already exist (for clean re-run)
DROP TABLE IF EXISTS trainer_summary;
DROP TABLE IF EXISTS sessions;
DROP TABLE IF EXISTS payments;
DROP TABLE IF EXISTS plans;
DROP TABLE IF EXISTS trainers;
DROP TABLE IF EXISTS members;

-- 1. Normalized Tables

CREATE TABLE members (
    member_id INT PRIMARY KEY,
    full_name VARCHAR(100),
    email VARCHAR(100),
    join_date DATE
);

CREATE TABLE trainers (
    trainer_id INT PRIMARY KEY,
    full_name VARCHAR(100),
    specialization VARCHAR(100)
);

CREATE TABLE plans (
    plan_id INT PRIMARY KEY,
    plan_name VARCHAR(100),
    price DECIMAL(8,2),
    duration_days INT
);

CREATE TABLE payments (
    payment_id INT PRIMARY KEY,
    member_id INT,
    plan_id INT,
    payment_date DATE,
    amount DECIMAL(8,2),
    FOREIGN KEY (member_id) REFERENCES members(member_id),
    FOREIGN KEY (plan_id) REFERENCES plans(plan_id)
);

CREATE TABLE sessions (
    session_id INT PRIMARY KEY,
    member_id INT,
    trainer_id INT,
    session_date DATE,
    duration_minutes INT,
    FOREIGN KEY (member_id) REFERENCES members(member_id),
    FOREIGN KEY (trainer_id) REFERENCES trainers(trainer_id)
);

-- 2. Sample Data

INSERT INTO members VALUES 
(1, 'Ravi Kumar', 'ravi@example.com', '2024-01-05'),
(2, 'Sneha Mehta', 'sneha@example.com', '2024-02-10'),
(3, 'Amit Rao', 'amit@example.com', '2024-03-15');

INSERT INTO trainers VALUES 
(1, 'Karan Singh', 'Weight Training'),
(2, 'Divya Sharma', 'Yoga');

INSERT INTO plans VALUES 
(1, 'Monthly', 1200.00, 30),
(2, 'Quarterly', 3300.00, 90),
(3, 'Yearly', 12000.00, 365);

INSERT INTO payments VALUES 
(1, 1, 1, '2024-01-05', 1200.00),
(2, 2, 2, '2024-02-10', 3300.00),
(3, 3, 3, '2024-03-15', 12000.00);

INSERT INTO sessions VALUES 
(1, 1, 1, '2024-07-01', 60),
(2, 1, 1, '2024-07-03', 60),
(3, 2, 2, '2024-07-01', 45),
(4, 2, 2, '2024-07-02', 50),
(5, 2, 2, '2024-07-04', 45),
(6, 3, 1, '2024-07-05', 60),
(7, 3, 1, '2024-07-06', 60),
(8, 1, 1, '2024-07-06', 55);

-- 3. Indexes

CREATE INDEX idx_session_date ON sessions(session_date);
CREATE INDEX idx_member_id ON sessions(member_id);
CREATE INDEX idx_trainer_id ON sessions(trainer_id);

-- 4. EXPLAIN: Trainer performance report

EXPLAIN
SELECT 
    t.full_name,
    COUNT(s.session_id) AS total_sessions,
    SUM(s.duration_minutes) AS total_minutes
FROM sessions s
JOIN trainers t ON s.trainer_id = t.trainer_id
GROUP BY s.trainer_id;

-- 5. Subquery: Members with highest attendance

SELECT 
    member_id,
    COUNT(*) AS total_sessions
FROM sessions
GROUP BY member_id
ORDER BY total_sessions DESC
LIMIT 1;

-- 6. Denormalized trainer-wise session summary table

CREATE TABLE trainer_summary (
    trainer_id INT,
    trainer_name VARCHAR(100),
    total_sessions INT,
    total_duration INT
);

INSERT INTO trainer_summary (trainer_id, trainer_name, total_sessions, total_duration)
SELECT 
    t.trainer_id,
    t.full_name,
    COUNT(s.session_id),
    SUM(s.duration_minutes)
FROM sessions s
JOIN trainers t ON s.trainer_id = t.trainer_id
GROUP BY t.trainer_id;

-- 7. LIMIT: Top 5 most consistent members

SELECT 
    m.member_id,
    m.full_name,
    COUNT(s.session_id) AS session_count
FROM sessions s
JOIN members m ON s.member_id = m.member_id
GROUP BY m.member_id
ORDER BY session_count DESC
LIMIT 5;
