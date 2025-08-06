CREATE DATABASE IF NOT EXISTS library_mgmt_db;
USE library_mgmt_db;

DROP VIEW IF EXISTS view_book_availability;
DROP PROCEDURE IF EXISTS issue_book;
DROP FUNCTION IF EXISTS get_due_date;
DROP TRIGGER IF EXISTS after_issue;
DROP TABLE IF EXISTS issues, members, books, suppliers;

CREATE TABLE suppliers (
    supplier_id INT PRIMARY KEY AUTO_INCREMENT,
    supplier_name VARCHAR(100)
);

CREATE TABLE books (
    book_id INT PRIMARY KEY AUTO_INCREMENT,
    title VARCHAR(200),
    author VARCHAR(100),
    purchase_price DECIMAL(8,2),
    availability INT,
    supplier_id INT,
    FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id)
);

CREATE TABLE members (
    member_id INT PRIMARY KEY AUTO_INCREMENT,
    member_name VARCHAR(100),
    join_date DATE
);

CREATE TABLE issues (
    issue_id INT PRIMARY KEY AUTO_INCREMENT,
    member_id INT,
    book_id INT,
    issue_date DATE,
    return_due_date DATE,
    FOREIGN KEY (member_id) REFERENCES members(member_id),
    FOREIGN KEY (book_id) REFERENCES books(book_id)
);

INSERT INTO suppliers (supplier_name) VALUES
('Oxford Publications'),
('Pearson Books');

INSERT INTO books (title, author, purchase_price, availability, supplier_id) VALUES
('Introduction to Algorithms', 'Thomas H. Cormen', 600.00, 3, 1),
('Database Systems', 'C.J. Date', 450.00, 2, 2),
('Operating Systems', 'Andrew S. Tanenbaum', 500.00, 4, 1);

CREATE VIEW view_book_availability AS
SELECT
    book_id,
    title,
    author,
    availability
FROM books;

DELIMITER $$
CREATE PROCEDURE issue_book(IN p_member_id INT, IN p_book_id INT)
BEGIN
    DECLARE stock INT;
    DECLARE today DATE;
    DECLARE due DATE;
    SET today = CURRENT_DATE();
    SET due = get_due_date(today);
    SELECT availability INTO stock FROM books WHERE book_id = p_book_id;
    IF stock < 1 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Book not available';
    END IF;
    INSERT INTO issues (member_id, book_id, issue_date, return_due_date) VALUES (p_member_id, p_book_id, today, due);
    UPDATE books SET availability = availability - 1 WHERE book_id = p_book_id;
END $$
DELIMITER ;

DELIMITER $$
CREATE FUNCTION get_due_date(p_issue_date DATE)
RETURNS DATE
DETERMINISTIC
BEGIN
    RETURN DATE_ADD(p_issue_date, INTERVAL 14 DAY);
END $$
DELIMITER ;

DELIMITER $$
CREATE TRIGGER after_issue
AFTER INSERT ON issues
FOR EACH ROW
BEGIN
    UPDATE books SET availability = availability - 1 WHERE book_id = NEW.book_id;
END $$
DELIMITER ;
