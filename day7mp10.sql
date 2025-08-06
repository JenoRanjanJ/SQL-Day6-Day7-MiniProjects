CREATE DATABASE IF NOT EXISTS banking_system_db10;
USE banking_system_db10;

CREATE TABLE accounts (
    account_id INT PRIMARY KEY AUTO_INCREMENT,
    account_number VARCHAR(20) UNIQUE,
    customer_name VARCHAR(100),
    balance DECIMAL(12, 2),
    fraud_flag BOOLEAN DEFAULT FALSE
);

CREATE TABLE transactions (
    transaction_id INT PRIMARY KEY AUTO_INCREMENT,
    from_account INT,
    to_account INT,
    amount DECIMAL(12, 2),
    transaction_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (from_account) REFERENCES accounts(account_id),
    FOREIGN KEY (to_account) REFERENCES accounts(account_id)
);

CREATE VIEW view_account_summary AS
SELECT account_id, account_number, customer_name, balance
FROM accounts
WHERE fraud_flag = FALSE;

DELIMITER //

CREATE PROCEDURE transfer_funds(IN from_ac INT, IN to_ac INT, IN amount DECIMAL(12, 2))
BEGIN
    DECLARE sender_balance DECIMAL(12,2);
    SELECT balance INTO sender_balance FROM accounts WHERE account_id = from_ac;
    IF sender_balance >= amount THEN
        UPDATE accounts SET balance = balance - amount WHERE account_id = from_ac;
        UPDATE accounts SET balance = balance + amount WHERE account_id = to_ac;
        INSERT INTO transactions (from_account, to_account, amount) VALUES (from_ac, to_ac, amount);
    ELSE
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Insufficient balance';
    END IF;
END;
//

DELIMITER ;

DELIMITER //

CREATE FUNCTION get_transaction_count(ac_id INT) RETURNS INT
DETERMINISTIC
BEGIN
    DECLARE txn_count INT;
    SELECT COUNT(*) INTO txn_count FROM transactions WHERE from_account = ac_id OR to_account = ac_id;
    RETURN txn_count;
END;
//

DELIMITER ;

DELIMITER //

CREATE TRIGGER before_transfer
BEFORE INSERT ON transactions
FOR EACH ROW
BEGIN
    DECLARE current_balance DECIMAL(12,2);
    SELECT balance INTO current_balance FROM accounts WHERE account_id = NEW.from_account;
    IF current_balance < NEW.amount THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Overdraft not allowed';
    END IF;
END;
//

DELIMITER ;
