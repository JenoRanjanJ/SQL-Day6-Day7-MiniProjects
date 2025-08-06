CREATE DATABASE IF NOT EXISTS hospital_mgmt_db;
USE hospital_mgmt_db;

DROP VIEW IF EXISTS view_patient_summary;
DROP PROCEDURE IF EXISTS add_patient_visit;
DROP FUNCTION IF EXISTS get_doctor_schedule;
DROP TRIGGER IF EXISTS after_insert_appointment;
DROP TABLE IF EXISTS visits, appointments, patients, doctors;

CREATE TABLE patients (
    patient_id INT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(100),
    date_of_birth DATE
);

CREATE TABLE doctors (
    doctor_id INT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(100),
    specialization VARCHAR(100),
    available BOOLEAN DEFAULT TRUE
);

CREATE TABLE appointments (
    appointment_id INT PRIMARY KEY AUTO_INCREMENT,
    patient_id INT,
    doctor_id INT,
    appointment_date DATETIME,
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id),
    FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id)
);

CREATE TABLE visits (
    visit_id INT PRIMARY KEY AUTO_INCREMENT,
    appointment_id INT,
    visit_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    notes TEXT,
    FOREIGN KEY (appointment_id) REFERENCES appointments(appointment_id)
);

INSERT INTO patients (full_name, date_of_birth) VALUES
('Anita Reddy', '1990-04-15'),
('Rahul Dev', '1985-09-21');

INSERT INTO doctors (full_name, specialization) VALUES
('Dr. Neha Sharma', 'Cardiology'),
('Dr. Arjun Kapoor', 'Dermatology');

CREATE VIEW view_patient_summary AS
SELECT 
    p.full_name,
    TIMESTAMPDIFF(YEAR, p.date_of_birth, CURDATE()) AS age,
    (SELECT a.appointment_date 
     FROM appointments a 
     WHERE a.patient_id = p.patient_id 
     ORDER BY a.appointment_date DESC 
     LIMIT 1) AS latest_appointment
FROM patients p;

DELIMITER $$
CREATE PROCEDURE add_patient_visit(IN p_appointment_id INT, IN p_notes TEXT)
BEGIN
    INSERT INTO visits (appointment_id, notes) 
    VALUES (p_appointment_id, p_notes);
END $$
DELIMITER ;

DELIMITER $$
CREATE FUNCTION get_doctor_schedule(p_doctor_id INT)
RETURNS TEXT
DETERMINISTIC
BEGIN
    DECLARE schedule TEXT;
    SELECT GROUP_CONCAT(DATE_FORMAT(appointment_date, '%Y-%m-%d %H:%i')) 
    INTO schedule
    FROM appointments 
    WHERE doctor_id = p_doctor_id 
    ORDER BY appointment_date;
    RETURN schedule;
END $$
DELIMITER ;

DELIMITER $$
CREATE TRIGGER after_insert_appointment
AFTER INSERT ON appointments
FOR EACH ROW
BEGIN
    UPDATE doctors 
    SET available = FALSE 
    WHERE doctor_id = NEW.doctor_id;
END $$
DELIMITER ;
