-- Create and use new database
CREATE DATABASE IF NOT EXISTS flight_reservation_db;
USE flight_reservation_db;

-- Drop existing tables if needed
DROP TABLE IF EXISTS frequent_flyer_summary;
DROP TABLE IF EXISTS bookings;
DROP TABLE IF EXISTS flights;
DROP TABLE IF EXISTS passengers;
DROP TABLE IF EXISTS airlines;
DROP TABLE IF EXISTS airports;

-- Create normalized tables (3NF)

CREATE TABLE airlines (
    airline_id INT PRIMARY KEY,
    airline_name VARCHAR(100)
);

CREATE TABLE airports (
    airport_id INT PRIMARY KEY,
    airport_code VARCHAR(10),
    airport_name VARCHAR(100),
    city VARCHAR(100),
    country VARCHAR(100)
);

CREATE TABLE passengers (
    passenger_id INT PRIMARY KEY,
    full_name VARCHAR(100),
    email VARCHAR(100),
    passport_number VARCHAR(20)
);

CREATE TABLE flights (
    flight_id INT PRIMARY KEY,
    flight_number VARCHAR(20),
    airline_id INT,
    departure_airport INT,
    arrival_airport INT,
    flight_date DATE,
    departure_time TIME,
    arrival_time TIME,
    FOREIGN KEY (airline_id) REFERENCES airlines(airline_id),
    FOREIGN KEY (departure_airport) REFERENCES airports(airport_id),
    FOREIGN KEY (arrival_airport) REFERENCES airports(airport_id)
);

CREATE TABLE bookings (
    booking_id INT PRIMARY KEY,
    passenger_id INT,
    flight_id INT,
    booking_date DATE,
    seat_number VARCHAR(10),
    FOREIGN KEY (passenger_id) REFERENCES passengers(passenger_id),
    FOREIGN KEY (flight_id) REFERENCES flights(flight_id)
);

-- Sample data

INSERT INTO airlines VALUES 
(1, 'Air India'), 
(2, 'IndiGo');

INSERT INTO airports VALUES 
(1, 'DEL', 'Indira Gandhi Intl', 'Delhi', 'India'),
(2, 'BOM', 'Chhatrapati Shivaji Intl', 'Mumbai', 'India'),
(3, 'BLR', 'Kempegowda Intl', 'Bangalore', 'India');

INSERT INTO passengers VALUES 
(1, 'John Doe', 'john@example.com', 'P1234567'),
(2, 'Jane Smith', 'jane@example.com', 'P7654321');

INSERT INTO flights VALUES 
(1, 'AI101', 1, 1, 2, '2025-08-10', '10:00:00', '12:00:00'),
(2, '6E202', 2, 2, 3, '2025-08-11', '15:00:00', '17:00:00'),
(3, 'AI303', 1, 3, 1, '2025-08-12', '08:00:00', '10:30:00');

INSERT INTO bookings VALUES 
(1, 1, 1, '2025-08-01', '12A'),
(2, 1, 2, '2025-08-02', '14C'),
(3, 2, 3, '2025-08-03', '10B');

-- Indexes

CREATE INDEX idx_flights_flight_date ON flights(flight_date);
CREATE INDEX idx_flights_departure_airport ON flights(departure_airport);
CREATE INDEX idx_bookings_passenger_id ON bookings(passenger_id);

-- EXPLAIN: Search by airport and date

EXPLAIN
SELECT 
    f.flight_number, a1.airport_name AS from_airport, a2.airport_name AS to_airport, f.flight_date
FROM 
    flights f
JOIN airports a1 ON f.departure_airport = a1.airport_id
JOIN airports a2 ON f.arrival_airport = a2.airport_id
WHERE 
    f.departure_airport = 1 AND f.flight_date = '2025-08-10';

-- Subquery: Passengers with most flights

SELECT 
    p.full_name, COUNT(b.booking_id) AS total_flights
FROM 
    passengers p
JOIN bookings b ON p.passenger_id = b.passenger_id
GROUP BY p.passenger_id, p.full_name
ORDER BY total_flights DESC;

-- Denormalized frequent flyer report

CREATE TABLE frequent_flyer_summary AS
SELECT 
    p.passenger_id,
    p.full_name,
    COUNT(b.booking_id) AS total_flights,
    MIN(f.flight_date) AS first_flight,
    MAX(f.flight_date) AS last_flight
FROM 
    passengers p
JOIN bookings b ON p.passenger_id = b.passenger_id
JOIN flights f ON b.flight_id = f.flight_id
GROUP BY p.passenger_id, p.full_name;

-- LIMIT: Next 5 upcoming flights

SELECT 
    f.flight_number, f.flight_date, f.departure_time, a.airport_name AS from_airport
FROM 
    flights f
JOIN airports a ON f.departure_airport = a.airport_id
WHERE 
    f.flight_date >= CURDATE()
ORDER BY f.flight_date ASC, f.departure_time ASC
LIMIT 5;
