CREATE DATABASE IF NOT EXISTS ecommerce_order_db;
USE ecommerce_order_db;

DROP VIEW IF EXISTS view_order_summary;
DROP VIEW IF EXISTS view_customer_readonly;
DROP PROCEDURE IF EXISTS place_order;
DROP FUNCTION IF EXISTS get_order_total;
DROP TRIGGER IF EXISTS after_order_insert;
DROP TABLE IF EXISTS order_audit, order_items, orders, products, customers;

CREATE TABLE customers (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_name VARCHAR(100),
    email VARCHAR(100)
);

CREATE TABLE products (
    product_id INT PRIMARY KEY AUTO_INCREMENT,
    product_name VARCHAR(100),
    price DECIMAL(10,2)
);

CREATE TABLE orders (
    order_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT,
    order_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

CREATE TABLE order_items (
    order_item_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT,
    product_id INT,
    quantity INT,
    discount DECIMAL(5,2) DEFAULT 0.00,
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

CREATE TABLE order_audit (
    audit_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT,
    log_time DATETIME DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO customers (customer_name, email) VALUES
('Priya Mehra', 'priya@example.com'),
('Rohan Singh', 'rohan@example.com');

INSERT INTO products (product_name, price) VALUES
('Smartphone', 18000.00),
('Bluetooth Speaker', 3200.00),
('Laptop', 55000.00);

CREATE VIEW view_order_summary AS
SELECT 
    o.order_id,
    c.customer_name,
    (SELECT SUM((p.price - (p.price * oi.discount / 100)) * oi.quantity)
     FROM order_items oi
     JOIN products p ON oi.product_id = p.product_id
     WHERE oi.order_id = o.order_id) AS total_amount
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id;

CREATE VIEW view_customer_readonly AS
SELECT customer_id, customer_name, email FROM customers;

DELIMITER $$
CREATE PROCEDURE place_order(IN p_customer_id INT, IN p_product_id INT, IN p_quantity INT, IN p_discount DECIMAL(5,2))
BEGIN
    DECLARE new_order_id INT;
    INSERT INTO orders (customer_id) VALUES (p_customer_id);
    SET new_order_id = LAST_INSERT_ID();
    INSERT INTO order_items (order_id, product_id, quantity, discount)
    VALUES (new_order_id, p_product_id, p_quantity, p_discount);
END $$
DELIMITER ;

DELIMITER $$
CREATE FUNCTION get_order_total(p_order_id INT)
RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN
    DECLARE total DECIMAL(10,2);
    SELECT SUM((p.price - (p.price * oi.discount / 100)) * oi.quantity)
    INTO total
    FROM order_items oi
    JOIN products p ON oi.product_id = p.product_id
    WHERE oi.order_id = p_order_id;
    RETURN total;
END $$
DELIMITER ;

DELIMITER $$
CREATE TRIGGER after_order_insert
AFTER INSERT ON orders
FOR EACH ROW
BEGIN
    INSERT INTO order_audit (order_id) VALUES (NEW.order_id);
END $$
DELIMITER ;
