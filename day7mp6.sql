CREATE DATABASE IF NOT EXISTS gym_attendance_db;
USE gym_attendance_db;

DROP VIEW IF EXISTS view_attendance_summary;
DROP VIEW IF EXISTS view_active_members;
DROP PROCEDURE IF EXISTS log_attendance;
DROP FUNCTION IF EXISTS get_monthly_visits;
DROP TRIGGER IF EXISTS after_attendance;
DROP TABLE IF EXISTS attendance, members, trainers, sessions;

CREATE TABLE trainers (
    trainer_id INT PRIMARY KEY AUTO_INCREMENT,
    trainer_name VARCHAR(100)
);

CREATE TABLE members (
    member_id INT PRIMARY KEY AUTO_INCREMENT,
    member_name VARCHAR(100),
    contact VARCHAR(15),
    points INT DEFAULT 0
);

CREATE TABLE sessions (
    session_id INT PRIMARY KEY AUTO_INCREMENT,
    trainer_id INT,
    session_name VARCHAR(100),
    session_date DATE,
    FOREIGN KEY (trainer_id) REFERENCES trainers(trainer_id)
);

CREATE TABLE attendance (
    attendance_id INT PRIMARY KEY AUTO_INCREMENT,
    member_id INT,
    session_id INT,
    attendance_date DATE,
    FOREIGN KEY (member_id) REFERENCES members(member_id),
    FOREIGN KEY (session_id) REFERENCES sessions(session_id)
);

INSERT INTO trainers (trainer_name) VALUES
('Amit Sharma'),
('Priya Verma');

INSERT INTO members (member_name, contact) VALUES
('Ravi Kumar', '9876543210'),
('Anita Desai', '9123456780');

INSERT INTO sessions (trainer_id, session_name, session_date) VALUES
(1, 'Morning Cardio', '2025-08-06'),
(2, 'Evening Strength', '2025-08-06');

CREATE VIEW view_attendance_summary AS
SELECT 
    a.attendance_id,
    m.member_name,
    s.session_name,
    s.session_date
FROM attendance a
JOIN members m ON a.member_id = m.member_id
JOIN sessions s ON a.session_id = s.session_id;

CREATE VIEW view_active_members AS
SELECT 
    m.member_id,
    m.member_name,
    m.points
FROM members m
WHERE m.points > 0;

DELIMITER $$
CREATE PROCEDURE log_attendance(IN p_member_id INT, IN p_session_id INT)
BEGIN
    DECLARE today DATE;
    SET today = CURRENT_DATE();
    INSERT INTO attendance (member_id, session_id, attendance_date) VALUES (p_member_id, p_session_id, today);
END $$
DELIMITER ;

DELIMITER $$
CREATE FUNCTION get_monthly_visits(p_member_id INT)
RETURNS INT
DETERMINISTIC
BEGIN
    DECLARE visit_count INT;
    SELECT COUNT(*) INTO visit_count
    FROM attendance
    WHERE member_id = p_member_id AND MONTH(attendance_date) = MONTH(CURRENT_DATE())
    AND YEAR(attendance_date) = YEAR(CURRENT_DATE());
    RETURN visit_count;
END $$
DELIMITER ;

DELIMITER $$
CREATE TRIGGER after_attendance
AFTER INSERT ON attendance
FOR EACH ROW
BEGIN
    UPDATE members SET points = points + 10 WHERE member_id = NEW.member_id;
END $$
DELIMITER ;
