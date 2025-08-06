-- Create and select new database
CREATE DATABASE IF NOT EXISTS hospital_records_db;
USE hospital_records_db;

-- Drop tables if they exist
DROP TABLE IF EXISTS medications;
DROP TABLE IF EXISTS appointments;
DROP TABLE IF EXISTS patients;
DROP TABLE IF EXISTS doctors;
DROP TABLE IF EXISTS departments;

-- Step 1: Normalized tables (3NF)

CREATE TABLE departments (
    department_id INT PRIMARY KEY,
    name VARCHAR(100)
);

CREATE TABLE doctors (
    doctor_id INT PRIMARY KEY,
    name VARCHAR(100),
    department_id INT,
    FOREIGN KEY (department_id) REFERENCES departments(department_id)
);

CREATE TABLE patients (
    patient_id INT PRIMARY KEY,
    name VARCHAR(100),
    dob DATE,
    gender VARCHAR(10)
);

CREATE TABLE appointments (
    appointment_id INT PRIMARY KEY,
    patient_id INT,
    doctor_id INT,
    appointment_date DATETIME,
    reason VARCHAR(255),
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id),
    FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id)
);

CREATE TABLE medications (
    medication_id INT PRIMARY KEY,
    patient_id INT,
    medication_name VARCHAR(100),
    dosage VARCHAR(50),
    prescribed_date DATE,
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id)
);

-- Step 2: Sample Data

INSERT INTO departments VALUES
(1, 'Cardiology'),
(2, 'Neurology'),
(3, 'General Medicine');

INSERT INTO doctors VALUES
(1, 'Dr. Smith', 1),
(2, 'Dr. Brown', 2),
(3, 'Dr. Lee', 3);

INSERT INTO patients VALUES
(1, 'Alice Johnson', '1985-02-15', 'Female'),
(2, 'Bob Miller', '1990-06-30', 'Male'),
(3, 'Clara Davis', '1978-11-21', 'Female');

INSERT INTO appointments VALUES
(101, 1, 1, '2025-08-01 10:00:00', 'Chest pain'),
(102, 2, 2, '2025-08-02 14:00:00', 'Headache'),
(103, 1, 1, '2025-08-05 09:30:00', 'Follow-up'),
(104, 3, 3, '2025-08-06 12:00:00', 'Fever'),
(105, 1, 3, '2025-08-07 11:00:00', 'General checkup'),
(106, 1, 1, '2025-08-08 10:15:00', 'ECG'),
(107, 1, 1, '2025-08-09 09:45:00', 'Consultation');

INSERT INTO medications VALUES
(1, 1, 'Aspirin', '75mg', '2025-08-01'),
(2, 2, 'Paracetamol', '500mg', '2025-08-02'),
(3, 1, 'Atorvastatin', '10mg', '2025-08-05');

-- Step 3: Create indexes

CREATE INDEX idx_appointments_date ON appointments(appointment_date);
CREATE INDEX idx_appointments_patient ON appointments(patient_id);
CREATE INDEX idx_appointments_doctor ON appointments(doctor_id);

-- Step 4: Analyze execution plan

EXPLAIN SELECT * FROM appointments WHERE patient_id = 1 ORDER BY appointment_date DESC;

-- Step 5: Subquery to find patients with the most visits

SELECT 
    patient_id, 
    name, 
    total_visits
FROM (
    SELECT 
        p.patient_id,
        p.name,
        COUNT(a.appointment_id) AS total_visits
    FROM patients p
    JOIN appointments a ON p.patient_id = a.patient_id
    GROUP BY p.patient_id, p.name
    ORDER BY total_visits DESC
    LIMIT 1
) AS most_visited;

-- Step 6: Denormalized view for dashboard analytics

CREATE OR REPLACE VIEW dashboard_appointment_summary AS
SELECT 
    a.appointment_id,
    p.name AS patient_name,
    d.name AS doctor_name,
    dept.name AS department,
    a.appointment_date,
    a.reason
FROM appointments a
JOIN patients p ON a.patient_id = p.patient_id
JOIN doctors d ON a.doctor_id = d.doctor_id
JOIN departments dept ON d.department_id = dept.department_id;

-- Step 7: Last 5 appointments for a patient (example for patient_id = 1)

SELECT *
FROM appointments
WHERE patient_id = 1
ORDER BY appointment_date DESC
LIMIT 5;
