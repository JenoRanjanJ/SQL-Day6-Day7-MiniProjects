CREATE DATABASE IF NOT EXISTS hotel_booking_db;
USE hotel_booking_db;

DROP VIEW IF EXISTS view_available_rooms;
DROP PROCEDURE IF EXISTS book_room;
DROP FUNCTION IF EXISTS calculate_stay_cost;
DROP TRIGGER IF EXISTS after_booking;
DROP TABLE IF EXISTS bookings, rooms, guests, payments;

CREATE TABLE guests (
    guest_id INT PRIMARY KEY AUTO_INCREMENT,
    guest_name VARCHAR(100),
    contact VARCHAR(15)
);

CREATE TABLE rooms (
    room_id INT PRIMARY KEY AUTO_INCREMENT,
    room_number VARCHAR(10),
    room_type VARCHAR(50),
    rate_per_night DECIMAL(10, 2),
    is_available BOOLEAN DEFAULT TRUE,
    maintenance_flag BOOLEAN DEFAULT FALSE
);

CREATE TABLE bookings (
    booking_id INT PRIMARY KEY AUTO_INCREMENT,
    guest_id INT,
    room_id INT,
    check_in DATE,
    check_out DATE,
    total_cost DECIMAL(10, 2),
    FOREIGN KEY (guest_id) REFERENCES guests(guest_id),
    FOREIGN KEY (room_id) REFERENCES rooms(room_id)
);

CREATE TABLE payments (
    payment_id INT PRIMARY KEY AUTO_INCREMENT,
    booking_id INT,
    amount_paid DECIMAL(10, 2),
    payment_date DATE,
    FOREIGN KEY (booking_id) REFERENCES bookings(booking_id)
);

INSERT INTO guests (guest_name, contact) VALUES
('Karan Mehta', '9876543210'),
('Sneha Rao', '9123456780');

INSERT INTO rooms (room_number, room_type, rate_per_night, is_available, maintenance_flag) VALUES
('101', 'Deluxe', 2500.00, TRUE, FALSE),
('102', 'Suite', 4000.00, TRUE, TRUE);

CREATE VIEW view_available_rooms AS
SELECT 
    room_id,
    room_number,
    room_type,
    rate_per_night
FROM rooms
WHERE is_available = TRUE AND maintenance_flag = FALSE;

DELIMITER $$
CREATE PROCEDURE book_room(
    IN p_guest_id INT,
    IN p_room_id INT,
    IN p_check_in DATE,
    IN p_check_out DATE
)
BEGIN
    DECLARE v_days INT;
    DECLARE v_rate DECIMAL(10,2);
    DECLARE v_total DECIMAL(10,2);
    SELECT DATEDIFF(p_check_out, p_check_in) INTO v_days;
    SELECT rate_per_night INTO v_rate FROM rooms WHERE room_id = p_room_id;
    SET v_total = v_days * v_rate;
    INSERT INTO bookings (guest_id, room_id, check_in, check_out, total_cost)
    VALUES (p_guest_id, p_room_id, p_check_in, p_check_out, v_total);
END $$
DELIMITER ;

DELIMITER $$
CREATE FUNCTION calculate_stay_cost(p_room_id INT, p_days INT)
RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN
    DECLARE cost DECIMAL(10,2);
    DECLARE rate DECIMAL(10,2);
    SELECT rate_per_night INTO rate FROM rooms WHERE room_id = p_room_id;
    SET cost = rate * p_days;
    RETURN cost;
END $$
DELIMITER ;

DELIMITER $$
CREATE TRIGGER after_booking
AFTER INSERT ON bookings
FOR EACH ROW
BEGIN
    UPDATE rooms SET is_available = FALSE WHERE room_id = NEW.room_id;
END $$
DELIMITER ;
