-- STEP 1: database
DROP DATABASE IF EXISTS retail_bank;
CREATE DATABASE retail_bank CHARACTER SET utf8mb4;
USE retail_bank;

-- STEP 2: tables + connections (foreign keys)
CREATE TABLE branches (
    branch_id VARCHAR(10) PRIMARY KEY,
    branch_name VARCHAR(100) NOT NULL, city VARCHAR(50), state VARCHAR(30), region VARCHAR(30),
    opening_date DATE, employee_count INT
);

CREATE TABLE customers (
    customer_id VARCHAR(20) PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL, last_name VARCHAR(50) NOT NULL, date_of_birth DATE NOT NULL,
    gender VARCHAR(20), city VARCHAR(50), state VARCHAR(30), customer_since DATE,
    kyc_status VARCHAR(20), segment VARCHAR(30), annual_income DECIMAL(12,2), credit_score INT,
    is_active VARCHAR(3)
);

CREATE TABLE accounts (
    account_id VARCHAR(20) PRIMARY KEY,
    customer_id VARCHAR(20) NOT NULL, branch_id VARCHAR(10) NOT NULL, account_type VARCHAR(30),
    open_date DATE, close_date DATE NULL, current_balance DECIMAL(15,2), interest_rate DECIMAL(5,2),
    overdraft_limit DECIMAL(12,2), status VARCHAR(20),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (branch_id) REFERENCES branches(branch_id)
);

CREATE TABLE cards (
    card_id VARCHAR(20) PRIMARY KEY,
    account_id VARCHAR(20) NOT NULL, card_type VARCHAR(20), issue_date DATE, expiry_date DATE,
    credit_limit DECIMAL(12,2), outstanding_balance DECIMAL(12,2), reward_points INT,
    is_active VARCHAR(3), network VARCHAR(20),
    FOREIGN KEY (account_id) REFERENCES accounts(account_id)
);

CREATE TABLE transactions (
    transaction_id VARCHAR(20) PRIMARY KEY,
    account_id VARCHAR(20) NOT NULL, transaction_date DATE, transaction_time TIME,
    transaction_type VARCHAR(30), amount DECIMAL(15,2), channel VARCHAR(30), description VARCHAR(50),
    balance_after DECIMAL(15,2), status VARCHAR(20),
    FOREIGN KEY (account_id) REFERENCES accounts(account_id)
);

CREATE TABLE loans (
    loan_id VARCHAR(20) PRIMARY KEY,
    customer_id VARCHAR(20) NOT NULL, branch_id VARCHAR(10) NOT NULL, loan_type VARCHAR(30),
    principal_amount DECIMAL(15,2), interest_rate DECIMAL(5,2), tenure_months INT,
    disbursement_date DATE, maturity_date DATE, emi_amount DECIMAL(12,2),
    outstanding_balance DECIMAL(15,2), loan_status VARCHAR(30), purpose VARCHAR(50),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (branch_id) REFERENCES branches(branch_id)
);

CREATE TABLE loan_payments (
    payment_id VARCHAR(20) PRIMARY KEY,
    loan_id VARCHAR(20) NOT NULL, payment_date DATE, scheduled_amount DECIMAL(12,2),
    paid_amount DECIMAL(12,2), principal_paid DECIMAL(12,2), interest_paid DECIMAL(12,2),
    penalty DECIMAL(12,2), days_late INT, payment_method VARCHAR(30), status VARCHAR(20),
    FOREIGN KEY (loan_id) REFERENCES loans(loan_id)
);

-- STEP 3: import data (parents first)
SET GLOBAL local_infile = 1;

LOAD DATA LOCAL INFILE 'C:/Users/ASUS/Downloads/branches (1).csv'
INTO TABLE branches
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(branch_id, branch_name, city, state, region, opening_date, employee_count);
USE retail_bank;

LOAD DATA LOCAL INFILE 'C:/Users/ASUS/Downloads/customers (1).csv'
INTO TABLE customers
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(customer_id, first_name, last_name, date_of_birth, gender, city, state, customer_since, kyc_status, segment, annual_income, credit_score, is_active);

LOAD DATA LOCAL INFILE 'C:/Users/ASUS/Downloads/accounts (1).csv'
INTO TABLE accounts
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(account_id, customer_id, branch_id, account_type, open_date, @close_date, current_balance, interest_rate, overdraft_limit, status)
SET close_date = NULLIF(@close_date, '');

LOAD DATA LOCAL INFILE 'C:/Users/ASUS/Downloads/cards (1).csv'
INTO TABLE cards
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(card_id, account_id, card_type, issue_date, expiry_date, credit_limit, outstanding_balance, reward_points, is_active, network);

LOAD DATA LOCAL INFILE 'C:/Users/ASUS/Downloads/transactions (1).csv'
INTO TABLE transactions
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(transaction_id, account_id, transaction_date, transaction_time, transaction_type, amount, channel, description, balance_after, status);

LOAD DATA LOCAL INFILE 'C:/Users/ASUS/Downloads/loans (1).csv'
INTO TABLE loans
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(loan_id, customer_id, branch_id, loan_type, principal_amount, interest_rate, tenure_months, disbursement_date, maturity_date, emi_amount, outstanding_balance, loan_status, purpose);

LOAD DATA LOCAL INFILE 'C:/Users/ASUS/Downloads/loan_payments (1).csv'
INTO TABLE loan_payments
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(payment_id, loan_id, payment_date, scheduled_amount, paid_amount, principal_paid, interest_paid, penalty, days_late, payment_method, status);

-- Verify row counts
SELECT 'branches' AS table_name, COUNT(*) AS total_rows FROM branches
UNION ALL SELECT 'customers', COUNT(*) FROM customers
UNION ALL SELECT 'accounts', COUNT(*) FROM accounts
UNION ALL SELECT 'cards', COUNT(*) FROM cards
UNION ALL SELECT 'transactions', COUNT(*) FROM transactions
UNION ALL SELECT 'loans', COUNT(*) FROM loans
UNION ALL SELECT 'loan_payments', COUNT(*) FROM loan_payments;

-- Test the connections with a join
SELECT c.customer_id, c.first_name, c.last_name, b.branch_name,
       l.loan_id, l.loan_type, p.payment_date, p.paid_amount
FROM customers c
JOIN loans l         ON l.customer_id = c.customer_id
JOIN branches b      ON b.branch_id   = l.branch_id
JOIN loan_payments p ON p.loan_id     = l.loan_id
LIMIT 20;
