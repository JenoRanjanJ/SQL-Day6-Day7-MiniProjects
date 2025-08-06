CREATE DATABASE IF NOT EXISTS flight_reservation_db;
USE flight_reservation_db;

DROP VIEW IF EXISTS view_flight_schedule;
DROP PROCEDURE IF EXISTS book_flight;
DROP FUNCTION IF EXISTS get_passenger_count;
DROP TRIGGER IF EXISTS after_checkin;
DROP TABLE IF EXISTS checkins, bookings, flights, passengers, airlines, airports;

CREATE TABLE airlines (
    airline_id INT PRIMARY KEY AUTO_INCREMENT,
    airline_name VARCHAR(100)
);

CREATE TABLE airports (
    airport_id INT PRIMARY KEY AUTO_INCREMENT,
    airport_name VARCHAR(100),
    location VARCHAR(100)
);

CREATE TABLE flights (
    flight_id INT PRIMARY KEY AUTO_INCREMENT,
    airline_id INT,
    departure_airport INT,
    arrival_airport INT,
    flight_date DATE,
    departure_time TIME,
    arrival_time TIME,
    internal_notes TEXT,
    FOREIGN KEY (airline_id) REFERENCES airlines(airline_id),
    FOREIGN KEY (departure_airport) REFERENCES airports(airport_id),
    FOREIGN KEY (arrival_airport) REFERENCES airports(airport_id)
);

CREATE TABLE passengers (
    passenger_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100),
    email VARCHAR(100)
);

CREATE TABLE bookings (
    booking_id INT PRIMARY KEY AUTO_INCREMENT,
    passenger_id INT,
    flight_id INT,
    pnr VARCHAR(10),
    booking_date DATE,
    FOREIGN KEY (passenger_id) REFERENCES passengers(passenger_id),
    FOREIGN KEY (flight_id) REFERENCES flights(flight_id)
);

CREATE TABLE checkins (
    checkin_id INT PRIMARY KEY AUTO_INCREMENT,
    booking_id INT,
    checkin_time DATETIME,
    boarded BOOLEAN DEFAULT FALSE,
    FOREIGN KEY (booking_id) REFERENCES bookings(booking_id)
);

INSERT INTO airlines (airline_name) VALUES ('SkyJet Airways');
INSERT INTO airports (airport_name, location) VALUES ('Indira Gandhi Intl', 'Delhi'), ('Chhatrapati Shivaji Intl', 'Mumbai');

INSERT INTO flights (airline_id, departure_airport, arrival_airport, flight_date, departure_time, arrival_time, internal_notes) 
VALUES (1, 1, 2, '2025-08-10', '10:00:00', '12:00:00', 'Maintenance crew assigned');

CREATE VIEW view_flight_schedule AS
SELECT 
    flight_id,
    airline_id,
    departure_airport,
    arrival_airport,
    flight_date,
    departure_time,
    arrival_time
FROM flights;

DELIMITER $$
CREATE PROCEDURE book_flight(
    IN p_passenger_id INT,
    IN p_flight_id INT,
    OUT p_pnr VARCHAR(10)
)
BEGIN
    DECLARE new_pnr VARCHAR(10);
    SET new_pnr = CONCAT('PNR', LPAD(FLOOR(RAND() * 1000000), 6, '0'));
    INSERT INTO bookings (passenger_id, flight_id, pnr, booking_date)
    VALUES (p_passenger_id, p_flight_id, new_pnr, CURDATE());
    SET p_pnr = new_pnr;
END $$
DELIMITER ;

DELIMITER $$
CREATE FUNCTION get_passenger_count(p_flight_id INT)
RETURNS INT
DETERMINISTIC
BEGIN
    DECLARE count INT;
    SELECT COUNT(*) INTO count FROM bookings WHERE flight_id = p_flight_id;
    RETURN count;
END $$
DELIMITER ;

DELIMITER $$
CREATE TRIGGER after_checkin
AFTER INSERT ON checkins
FOR EACH ROW
BEGIN
    UPDATE checkins SET boarded = TRUE WHERE checkin_id = NEW.checkin_id;
END $$
DELIMITER ;
