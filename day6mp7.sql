-- Create and use new database
CREATE DATABASE IF NOT EXISTS banking_system_db;
USE banking_system_db;

-- Drop tables if they exist
DROP TABLE IF EXISTS transactions;
DROP TABLE IF EXISTS accounts;
DROP TABLE IF EXISTS customers;
DROP TABLE IF EXISTS branches;

-- Create normalized tables (3NF)

CREATE TABLE branches (
    branch_id INT PRIMARY KEY,
    branch_name VARCHAR(100),
    city VARCHAR(100)
);

CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    full_name VARCHAR(100),
    email VARCHAR(100),
    phone VARCHAR(20)
);

CREATE TABLE accounts (
    account_id INT PRIMARY KEY,
    customer_id INT,
    account_no VARCHAR(20) UNIQUE,
    account_type VARCHAR(50),
    branch_id INT,
    opening_date DATE,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (branch_id) REFERENCES branches(branch_id)
);

CREATE TABLE transactions (
    transaction_id INT PRIMARY KEY,
    account_id INT,
    transaction_date DATE,
    transaction_type VARCHAR(10), -- DEBIT or CREDIT
    amount DECIMAL(10,2),
    description VARCHAR(255),
    FOREIGN KEY (account_id) REFERENCES accounts(account_id)
);

-- Insert sample data

INSERT INTO branches VALUES
(1, 'Main Branch', 'Mumbai'),
(2, 'East Branch', 'Delhi');

INSERT INTO customers VALUES
(1, 'Amit Sharma', 'amit@example.com', '9999988888'),
(2, 'Riya Kapoor', 'riya@example.com', '8888877777');

INSERT INTO accounts VALUES
(1, 1, 'ACC123', 'Savings', 1, '2023-01-01'),
(2, 2, 'ACC456', 'Current', 2, '2024-01-01');

INSERT INTO transactions VALUES
(1, 1, '2025-08-01', 'CREDIT', 10000.00, 'Salary'),
(2, 1, '2025-08-03', 'DEBIT', 2000.00, 'Groceries'),
(3, 1, '2025-08-05', 'DEBIT', 500.00, 'ATM withdrawal'),
(4, 2, '2025-08-02', 'CREDIT', 20000.00, 'Invoice'),
(5, 2, '2025-08-04', 'DEBIT', 1000.00, 'Bill payment');

-- Indexes

CREATE INDEX idx_account_no ON accounts(account_no);
CREATE INDEX idx_transaction_date ON transactions(transaction_date);
CREATE INDEX idx_branch_id ON accounts(branch_id);

-- EXPLAIN: Account balance check

EXPLAIN
SELECT 
    a.account_no,
    SUM(CASE 
            WHEN t.transaction_type = 'CREDIT' THEN t.amount
            WHEN t.transaction_type = 'DEBIT' THEN -t.amount
            ELSE 0
        END) AS balance
FROM 
    accounts a
JOIN 
    transactions t ON a.account_id = t.account_id
WHERE 
    a.account_no = 'ACC123'
GROUP BY 
    a.account_no;

-- Subquery: Running balance for account_id = 1

SELECT 
    t1.transaction_id,
    t1.transaction_date,
    t1.transaction_type,
    t1.amount,
    (
        SELECT SUM(
            CASE 
                WHEN t2.transaction_type = 'CREDIT' THEN t2.amount
                WHEN t2.transaction_type = 'DEBIT' THEN -t2.amount
                ELSE 0
            END
        )
        FROM transactions t2
        WHERE t2.account_id = t1.account_id
          AND t2.transaction_date <= t1.transaction_date
          AND t2.transaction_id <= t1.transaction_id
    ) AS running_balance
FROM 
    transactions t1
WHERE 
    t1.account_id = 1
ORDER BY 
    t1.transaction_date;

-- Denormalized statement view

CREATE VIEW account_statement AS
SELECT 
    c.full_name,
    a.account_no,
    t.transaction_date,
    t.transaction_type,
    t.amount,
    t.description,
    b.branch_name,
    b.city
FROM 
    transactions t
JOIN accounts a ON t.account_id = a.account_id
JOIN customers c ON a.customer_id = c.customer_id
JOIN branches b ON a.branch_id = b.branch_id;

-- LIMIT: Latest 10 transactions for account ACC123

SELECT 
    t.transaction_id,
    t.transaction_date,
    t.transaction_type,
    t.amount,
    t.description
FROM 
    transactions t
JOIN accounts a ON t.account_id = a.account_id
WHERE 
    a.account_no = 'ACC123'
ORDER BY 
    t.transaction_date DESC
LIMIT 10;
