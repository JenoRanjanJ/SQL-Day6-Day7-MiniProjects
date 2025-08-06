CREATE DATABASE IF NOT EXISTS movie_ticket_booking_db;
USE movie_ticket_booking_db;

DROP VIEW IF EXISTS view_now_showing;
DROP PROCEDURE IF EXISTS book_ticket;
DROP FUNCTION IF EXISTS get_available_seats;
DROP TRIGGER IF EXISTS before_booking;
DROP TABLE IF EXISTS bookings, seats, shows, movies;

CREATE TABLE movies (
    movie_id INT PRIMARY KEY AUTO_INCREMENT,
    title VARCHAR(100),
    genre VARCHAR(50),
    duration INT
);

CREATE TABLE shows (
    show_id INT PRIMARY KEY AUTO_INCREMENT,
    movie_id INT,
    show_time DATETIME,
    screen_number INT,
    seat_capacity INT,
    seat_held INT DEFAULT 0,
    FOREIGN KEY (movie_id) REFERENCES movies(movie_id)
);

CREATE TABLE seats (
    seat_id INT PRIMARY KEY AUTO_INCREMENT,
    show_id INT,
    seat_number VARCHAR(10),
    is_booked BOOLEAN DEFAULT FALSE,
    FOREIGN KEY (show_id) REFERENCES shows(show_id)
);

CREATE TABLE bookings (
    booking_id INT PRIMARY KEY AUTO_INCREMENT,
    seat_id INT,
    show_id INT,
    user_name VARCHAR(100),
    booking_time DATETIME,
    FOREIGN KEY (seat_id) REFERENCES seats(seat_id),
    FOREIGN KEY (show_id) REFERENCES shows(show_id)
);

INSERT INTO movies (title, genre, duration) VALUES ('Avengers: Endgame', 'Action', 181);
INSERT INTO shows (movie_id, show_time, screen_number, seat_capacity) VALUES (1, '2025-08-10 18:00:00', 1, 100);

CREATE VIEW view_now_showing AS
SELECT 
    s.show_id,
    m.title,
    s.show_time,
    s.screen_number
FROM shows s
JOIN movies m ON s.movie_id = m.movie_id;

DELIMITER $$
CREATE PROCEDURE book_ticket(
    IN p_show_id INT,
    IN p_seat_number VARCHAR(10),
    IN p_user_name VARCHAR(100)
)
BEGIN
    DECLARE sid INT;
    SELECT seat_id INTO sid FROM seats WHERE show_id = p_show_id AND seat_number = p_seat_number AND is_booked = FALSE LIMIT 1;
    IF sid IS NOT NULL THEN
        INSERT INTO bookings (seat_id, show_id, user_name, booking_time)
        VALUES (sid, p_show_id, p_user_name, NOW());
        UPDATE seats SET is_booked = TRUE WHERE seat_id = sid;
        UPDATE shows SET seat_held = seat_held + 1 WHERE show_id = p_show_id;
    END IF;
END $$
DELIMITER ;

DELIMITER $$
CREATE FUNCTION get_available_seats(p_show_id INT)
RETURNS INT
DETERMINISTIC
BEGIN
    DECLARE available INT;
    SELECT COUNT(*) INTO available FROM seats WHERE show_id = p_show_id AND is_booked = FALSE;
    RETURN available;
END $$
DELIMITER ;

DELIMITER $$
CREATE TRIGGER before_booking
BEFORE INSERT ON bookings
FOR EACH ROW
BEGIN
    DECLARE max_capacity INT;
    DECLARE current_held INT;
    SELECT seat_capacity, seat_held INTO max_capacity, current_held FROM shows WHERE show_id = NEW.show_id;
    IF current_held >= max_capacity THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Houseful – no more seats available';
    END IF;
END $$
DELIMITER ;
