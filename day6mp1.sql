CREATE DATABASE IF NOT EXISTS online_bookstore_db;
USE online_bookstore_db;

DROP TABLE IF EXISTS monthly_book_sales_summary;
DROP TABLE IF EXISTS sales;
DROP TABLE IF EXISTS books;
DROP TABLE IF EXISTS authors;
DROP TABLE IF EXISTS genres;
DROP TABLE IF EXISTS publishers;

CREATE TABLE authors (
    author_id INT PRIMARY KEY,
    name VARCHAR(100)
);

CREATE TABLE genres (
    genre_id INT PRIMARY KEY,
    genre_name VARCHAR(100)
);

CREATE TABLE publishers (
    publisher_id INT PRIMARY KEY,
    name VARCHAR(100)
);

CREATE TABLE books (
    book_id INT PRIMARY KEY,
    title VARCHAR(200),
    author_id INT,
    genre_id INT,
    publisher_id INT,
    price DECIMAL(10,2),
    publication_date DATE,
    FOREIGN KEY (author_id) REFERENCES authors(author_id),
    FOREIGN KEY (genre_id) REFERENCES genres(genre_id),
    FOREIGN KEY (publisher_id) REFERENCES publishers(publisher_id)
);

CREATE TABLE sales (
    sale_id INT PRIMARY KEY,
    book_id INT,
    quantity INT,
    sale_date DATE,
    FOREIGN KEY (book_id) REFERENCES books(book_id)
);

INSERT INTO authors VALUES (1, 'George Orwell'), (2, 'Jane Austen');
INSERT INTO genres VALUES (1, 'Dystopian'), (2, 'Romance');
INSERT INTO publishers VALUES (1, 'Penguin Books'), (2, 'HarperCollins');

INSERT INTO books VALUES
(101, '1984', 1, 1, 1, 15.99, '1949-06-08'),
(102, 'Pride and Prejudice', 2, 2, 2, 12.50, '1813-01-28');

INSERT INTO sales VALUES
(1, 101, 5, '2025-08-01'),
(2, 102, 8, '2025-08-02'),
(3, 101, 3, '2025-08-03');

CREATE INDEX idx_books_title_author ON books(title, author_id);

EXPLAIN SELECT * FROM books WHERE title = '1984' AND author_id = 1;

SELECT 
    b.book_id, b.title, a.name AS author, g.genre_name, p.name AS publisher, b.price
FROM 
    books b
JOIN authors a ON b.author_id = a.author_id
JOIN genres g ON b.genre_id = g.genre_id
JOIN publishers p ON b.publisher_id = p.publisher_id;

CREATE TABLE monthly_book_sales_summary (
    book_id INT,
    month_year VARCHAR(7),
    total_quantity INT,
    PRIMARY KEY (book_id, month_year)
);

INSERT INTO monthly_book_sales_summary (book_id, month_year, total_quantity)
SELECT 
    book_id,
    DATE_FORMAT(sale_date, '%Y-%m') AS month_year,
    SUM(quantity) AS total_quantity
FROM sales
GROUP BY book_id, month_year;

SELECT 
    b.book_id, b.title, SUM(s.quantity) AS total_sold
FROM 
    books b
JOIN sales s ON b.book_id = s.book_id
GROUP BY b.book_id, b.title
ORDER BY total_sold DESC
LIMIT 0, 10;
