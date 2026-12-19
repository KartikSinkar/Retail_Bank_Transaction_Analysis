USE retail_bank;

-- 1. Total number of customers  →  500
SELECT COUNT(*) AS total_customers FROM customers;

-- 2. Total number of accounts  →  700
SELECT COUNT(*) AS total_accounts FROM accounts;

-- 3. Account types  →  6: Checking, Savings, Business Checking,
--    Money Market, Certificate of Deposit, IRA
SELECT DISTINCT account_type FROM accounts;

-- 4. Active customers  →  375
SELECT COUNT(*) AS active_customers
FROM customers
WHERE is_active = 'Yes';

-- 5. Transaction types  →  6: Credit, Debit, Transfer,
--    ATM Withdrawal, Fee, Interest
SELECT DISTINCT transaction_type FROM transactions;

-- 6. Total amount of completed transactions  →  10,976,552.36
SELECT SUM(amount) AS total_completed_amount
FROM transactions
WHERE status = 'Completed';

-- 7. Loan types  →  6: Home, Auto, Personal, Education,
--    Business, Credit Builder
SELECT DISTINCT loan_type FROM loans;

-- 8. Total number of loans  →  300
SELECT COUNT(*) AS total_loans FROM loans;

-- 9. Card types  →  2: Credit, Debit
SELECT DISTINCT card_type FROM cards;

-- 10. Total outstanding loan balance  →  53,441,891.25
SELECT SUM(outstanding_balance) AS total_outstanding_balance
FROM loans;