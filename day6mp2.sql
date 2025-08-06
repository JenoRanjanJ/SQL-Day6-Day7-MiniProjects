-- Create and select new database
CREATE DATABASE IF NOT EXISTS ecommerce_catalog_db;
USE ecommerce_catalog_db;

-- Drop tables if they exist
DROP TABLE IF EXISTS reporting_product_sales;
DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS inventory;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS categories;
DROP TABLE IF EXISTS suppliers;

-- Create normalized schema (3NF)

CREATE TABLE categories (
    category_id INT PRIMARY KEY,
    category_name VARCHAR(100)
);

CREATE TABLE suppliers (
    supplier_id INT PRIMARY KEY,
    supplier_name VARCHAR(100)
);

CREATE TABLE products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100),
    category_id INT,
    supplier_id INT,
    price DECIMAL(10,2),
    FOREIGN KEY (category_id) REFERENCES categories(category_id),
    FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id)
);

CREATE TABLE inventory (
    product_id INT PRIMARY KEY,
    quantity_available INT,
    last_updated DATE,
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    order_date DATE,
    customer_name VARCHAR(100)
);

CREATE TABLE order_items (
    order_item_id INT PRIMARY KEY,
    order_id INT,
    product_id INT,
    quantity INT,
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- Insert sample data

INSERT INTO categories VALUES (1, 'Electronics'), (2, 'Books');
INSERT INTO suppliers VALUES (1, 'TechSupplier Inc.'), (2, 'BookWorld');

INSERT INTO products VALUES 
(101, 'Smartphone', 1, 1, 699.00),
(102, 'Laptop', 1, 1, 1200.00),
(103, 'Novel A', 2, 2, 15.00),
(104, 'Novel B', 2, 2, 20.00);

INSERT INTO inventory VALUES
(101, 100, '2025-08-01'),
(102, 50, '2025-08-01'),
(103, 200, '2025-08-01'),
(104, 150, '2025-08-01');

INSERT INTO orders VALUES 
(201, '2025-08-03', 'Alice'),
(202, '2025-08-04', 'Bob'),
(203, '2025-08-05', 'Charlie');

INSERT INTO order_items VALUES
(1, 201, 101, 2),
(2, 201, 103, 1),
(3, 202, 102, 1),
(4, 202, 104, 3),
(5, 203, 101, 1),
(6, 203, 103, 2);

-- Indexes

CREATE INDEX idx_products_name ON products(product_name);
CREATE INDEX idx_products_category ON products(category_id);
CREATE INDEX idx_products_supplier ON products(supplier_id);

-- EXPLAIN to optimize search

EXPLAIN SELECT * FROM products WHERE product_name LIKE '%Laptop%' AND category_id = 1;

-- Subquery: Products with highest total sales (by quantity)

SELECT product_id, product_name, total_quantity
FROM (
    SELECT p.product_id, p.product_name, SUM(oi.quantity) AS total_quantity
    FROM products p
    JOIN order_items oi ON p.product_id = oi.product_id
    GROUP BY p.product_id, p.product_name
    ORDER BY total_quantity DESC
    LIMIT 1
) AS top_selling;

-- Compare JOIN performance (with indexing already applied)

SELECT 
    p.product_id, p.product_name, c.category_name, s.supplier_name, i.quantity_available
FROM 
    products p
JOIN categories c ON p.category_id = c.category_id
JOIN suppliers s ON p.supplier_id = s.supplier_id
JOIN inventory i ON p.product_id = i.product_id;

-- Denormalized reporting table

CREATE TABLE reporting_product_sales (
    product_id INT,
    product_name VARCHAR(100),
    total_quantity_sold INT,
    total_revenue DECIMAL(12,2),
    PRIMARY KEY (product_id)
);

INSERT INTO reporting_product_sales (product_id, product_name, total_quantity_sold, total_revenue)
SELECT 
    p.product_id,
    p.product_name,
    SUM(oi.quantity) AS total_quantity_sold,
    SUM(oi.quantity * p.price) AS total_revenue
FROM 
    products p
JOIN order_items oi ON p.product_id = oi.product_id
GROUP BY p.product_id, p.product_name;

-- LIMIT for top 10 most ordered products

SELECT 
    p.product_id,
    p.product_name,
    SUM(oi.quantity) AS total_ordered
FROM 
    products p
JOIN order_items oi ON p.product_id = oi.product_id
GROUP BY p.product_id, p.product_name
ORDER BY total_ordered DESC
LIMIT 10;
