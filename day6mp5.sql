-- Create and use the new database
CREATE DATABASE IF NOT EXISTS hotel_booking_db;
USE hotel_booking_db;

-- Drop tables if they exist
DROP TABLE IF EXISTS daily_revenue_summary;
DROP TABLE IF EXISTS payments;
DROP TABLE IF EXISTS bookings;
DROP TABLE IF EXISTS rooms;
DROP TABLE IF EXISTS guests;
DROP TABLE IF EXISTS room_types;

-- Create normalized tables

CREATE TABLE room_types (
    room_type_id INT PRIMARY KEY,
    type_name VARCHAR(50),
    price_per_night DECIMAL(10, 2)
);

CREATE TABLE guests (
    guest_id INT PRIMARY KEY,
    name VARCHAR(100),
    email VARCHAR(100),
    phone VARCHAR(15)
);

CREATE TABLE rooms (
    room_id INT PRIMARY KEY,
    room_number VARCHAR(10),
    room_type_id INT,
    FOREIGN KEY (room_type_id) REFERENCES room_types(room_type_id)
);

CREATE TABLE bookings (
    booking_id INT PRIMARY KEY,
    guest_id INT,
    room_id INT,
    check_in DATE,
    check_out DATE,
    FOREIGN KEY (guest_id) REFERENCES guests(guest_id),
    FOREIGN KEY (room_id) REFERENCES rooms(room_id)
);

CREATE TABLE payments (
    payment_id INT PRIMARY KEY,
    booking_id INT,
    amount DECIMAL(10,2),
    payment_date DATE,
    payment_method VARCHAR(50),
    FOREIGN KEY (booking_id) REFERENCES bookings(booking_id)
);

-- Insert sample data

INSERT INTO room_types VALUES 
(1, 'Single', 100.00),
(2, 'Double', 150.00),
(3, 'Suite', 300.00);

INSERT INTO guests VALUES 
(1, 'Alice Smith', 'alice@example.com', '1111111111'),
(2, 'Bob Johnson', 'bob@example.com', '2222222222'),
(3, 'Charlie Brown', 'charlie@example.com', '3333333333');

INSERT INTO rooms VALUES 
(101, '101', 1),
(102, '102', 2),
(103, '103', 3);

INSERT INTO bookings VALUES 
(1, 1, 101, '2025-08-01', '2025-08-03'),
(2, 2, 102, '2025-08-02', '2025-08-05'),
(3, 3, 103, '2025-08-01', '2025-08-04');

INSERT INTO payments VALUES 
(1, 1, 200.00, '2025-08-01', 'Credit Card'),
(2, 2, 450.00, '2025-08-02', 'UPI'),
(3, 3, 900.00, '2025-08-01', 'Cash');

-- Create indexes

CREATE INDEX idx_rooms_room_type ON rooms(room_type_id);
CREATE INDEX idx_bookings_check_in ON bookings(check_in);
CREATE INDEX idx_bookings_guest_id ON bookings(guest_id);

-- EXPLAIN for booking history query

EXPLAIN
SELECT 
    g.name, b.check_in, b.check_out, r.room_number
FROM 
    guests g
JOIN bookings b ON g.guest_id = b.guest_id
JOIN rooms r ON b.room_id = r.room_id;

-- JOIN performance optimization: rooms + guests + payments

EXPLAIN
SELECT 
    g.name, r.room_number, p.amount, p.payment_date
FROM 
    guests g
JOIN bookings b ON g.guest_id = b.guest_id
JOIN rooms r ON b.room_id = r.room_id
JOIN payments p ON b.booking_id = p.booking_id;

-- Create denormalized daily revenue summary table

CREATE TABLE daily_revenue_summary AS
SELECT 
    p.payment_date,
    SUM(p.amount) AS total_revenue,
    COUNT(p.payment_id) AS total_transactions
FROM 
    payments p
GROUP BY p.payment_date;

-- Top 10 highest-paying guests

SELECT 
    g.name,
    SUM(p.amount) AS total_paid
FROM 
    guests g
JOIN bookings b ON g.guest_id = b.guest_id
JOIN payments p ON b.booking_id = p.booking_id
GROUP BY g.guest_id, g.name
ORDER BY total_paid DESC
LIMIT 10;
