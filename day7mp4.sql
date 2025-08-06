CREATE DATABASE IF NOT EXISTS online_food_delivery_db;
USE online_food_delivery_db;

DROP VIEW IF EXISTS view_menu_items;
DROP PROCEDURE IF EXISTS place_food_order;
DROP FUNCTION IF EXISTS get_delivery_eta;
DROP TRIGGER IF EXISTS after_order_placed;
DROP TABLE IF EXISTS delivery_queue, orders, order_items, food_items, suppliers;

CREATE TABLE suppliers (
    supplier_id INT PRIMARY KEY AUTO_INCREMENT,
    supplier_name VARCHAR(100),
    contact_info VARCHAR(100)
);

CREATE TABLE food_items (
    item_id INT PRIMARY KEY AUTO_INCREMENT,
    item_name VARCHAR(100),
    price DECIMAL(6,2),
    supplier_cost DECIMAL(6,2),
    stock INT,
    supplier_id INT,
    FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id)
);

CREATE TABLE orders (
    order_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_name VARCHAR(100),
    order_time DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE order_items (
    order_item_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT,
    item_id INT,
    quantity INT,
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (item_id) REFERENCES food_items(item_id)
);

CREATE TABLE delivery_queue (
    delivery_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT,
    status VARCHAR(50) DEFAULT 'Pending',
    eta_time DATETIME,
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
);

INSERT INTO suppliers (supplier_name, contact_info) VALUES
('Fresh Farms', 'fresh@example.com'),
('Daily Goods', 'daily@example.com');

INSERT INTO food_items (item_name, price, supplier_cost, stock, supplier_id) VALUES
('Veg Burger', 120.00, 60.00, 50, 1),
('Chicken Wrap', 180.00, 90.00, 40, 2),
('Paneer Pizza', 250.00, 130.00, 30, 1);

CREATE VIEW view_menu_items AS
SELECT 
    item_id,
    item_name,
    price,
    stock
FROM food_items;

DELIMITER $$
CREATE PROCEDURE place_food_order(
    IN p_customer_name VARCHAR(100),
    IN p_item_id INT,
    IN p_quantity INT,
    OUT p_order_id INT
)
BEGIN
    DECLARE available_stock INT;
    SELECT stock INTO available_stock FROM food_items WHERE item_id = p_item_id;
    IF available_stock < p_quantity THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Insufficient stock';
    END IF;
    INSERT INTO orders (customer_name) VALUES (p_customer_name);
    SET p_order_id = LAST_INSERT_ID();
    INSERT INTO order_items (order_id, item_id, quantity) VALUES (p_order_id, p_item_id, p_quantity);
    UPDATE food_items SET stock = stock - p_quantity WHERE item_id = p_item_id;
END $$
DELIMITER ;

DELIMITER $$
CREATE FUNCTION get_delivery_eta(p_order_id INT)
RETURNS DATETIME
DETERMINISTIC
BEGIN
    DECLARE eta DATETIME;
    SELECT order_time + INTERVAL 45 MINUTE INTO eta FROM orders WHERE order_id = p_order_id;
    RETURN eta;
END $$
DELIMITER ;

DELIMITER $$
CREATE TRIGGER after_order_placed
AFTER INSERT ON orders
FOR EACH ROW
BEGIN
    INSERT INTO delivery_queue (order_id, eta_time) VALUES (NEW.order_id, NEW.order_time + INTERVAL 45 MINUTE);
END $$
DELIMITER ;
