CREATE DATABASE IF NOT EXISTS university_result_db;
USE university_result_db;

DROP VIEW IF EXISTS view_student_grades;
DROP VIEW IF EXISTS view_final_results;
DROP PROCEDURE IF EXISTS update_grade;
DROP FUNCTION IF EXISTS calculate_gpa;
DROP TRIGGER IF EXISTS before_update_grades;
DROP TABLE IF EXISTS grade_audit, grades, students, subjects;

CREATE TABLE students (
    student_id INT PRIMARY KEY AUTO_INCREMENT,
    student_name VARCHAR(100)
);

CREATE TABLE subjects (
    subject_id INT PRIMARY KEY AUTO_INCREMENT,
    subject_name VARCHAR(100)
);

CREATE TABLE grades (
    grade_id INT PRIMARY KEY AUTO_INCREMENT,
    student_id INT,
    subject_id INT,
    marks INT,
    evaluator_name VARCHAR(100),
    is_locked BOOLEAN DEFAULT FALSE,
    FOREIGN KEY (student_id) REFERENCES students(student_id),
    FOREIGN KEY (subject_id) REFERENCES subjects(subject_id)
);

CREATE TABLE grade_audit (
    audit_id INT PRIMARY KEY AUTO_INCREMENT,
    grade_id INT,
    old_marks INT,
    new_marks INT,
    change_time DATETIME DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO students (student_name) VALUES
('Anjali Desai'), ('Karthik Rao');

INSERT INTO subjects (subject_name) VALUES
('Mathematics'), ('Physics'), ('Computer Science');

INSERT INTO grades (student_id, subject_id, marks, evaluator_name) VALUES
(1, 1, 85, 'Dr. Mehta'),
(1, 2, 90, 'Dr. Kapoor'),
(1, 3, 78, 'Dr. Sinha'),
(2, 1, 88, 'Dr. Mehta'),
(2, 2, 76, 'Dr. Kapoor'),
(2, 3, 82, 'Dr. Sinha');

CREATE VIEW view_student_grades AS
SELECT 
    g.grade_id,
    s.student_name,
    sub.subject_name,
    g.marks
FROM grades g
JOIN students s ON g.student_id = s.student_id
JOIN subjects sub ON g.subject_id = sub.subject_id;

CREATE VIEW view_final_results AS
SELECT 
    student_id,
    subject_id,
    marks
FROM grades
WHERE is_locked = TRUE;

DELIMITER $$
CREATE PROCEDURE update_grade(IN p_grade_id INT, IN p_new_marks INT)
BEGIN
    DECLARE v_old_marks INT;
    SELECT marks INTO v_old_marks FROM grades WHERE grade_id = p_grade_id;
    UPDATE grades SET marks = p_new_marks WHERE grade_id = p_grade_id;
    INSERT INTO grade_audit (grade_id, old_marks, new_marks)
    VALUES (p_grade_id, v_old_marks, p_new_marks);
END $$
DELIMITER ;

DELIMITER $$
CREATE FUNCTION calculate_gpa(p_student_id INT)
RETURNS DECIMAL(4,2)
DETERMINISTIC
BEGIN
    DECLARE avg_marks DECIMAL(5,2);
    SELECT AVG(marks) INTO avg_marks
    FROM grades
    WHERE student_id = p_student_id;
    RETURN avg_marks / 10;
END $$
DELIMITER ;

DELIMITER $$
CREATE TRIGGER before_update_grades
BEFORE UPDATE ON grades
FOR EACH ROW
BEGIN
    IF OLD.is_locked = TRUE THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Grade is locked and cannot be updated';
    END IF;
END $$
DELIMITER ;
