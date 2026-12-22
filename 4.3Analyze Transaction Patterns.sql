USE retail_bank;

-- 1. Transaction types
SELECT transaction_type, COUNT(*) AS transactions,
       ROUND(SUM(amount),0) AS total_amount, ROUND(AVG(amount),0) AS avg_amount
FROM transactions WHERE status = 'Completed'
GROUP BY transaction_type ORDER BY total_amount DESC;

-- 2. Channels
SELECT channel, COUNT(*) AS transactions,
       ROUND(SUM(amount),0) AS total_amount, ROUND(AVG(amount),0) AS avg_amount
FROM transactions WHERE status = 'Completed'
GROUP BY channel ORDER BY transactions DESC;

-- 3. Transaction amounts
SELECT CASE WHEN amount < 500 THEN '1. Under 500'
            WHEN amount < 1000 THEN '2. 500-999'
            WHEN amount < 5000 THEN '3. 1000-4999'
            WHEN amount < 10000 THEN '4. 5000-9999'
            ELSE '5. 10000+' END AS amount_band,
       COUNT(*) AS transactions, ROUND(SUM(amount),0) AS total_amount
FROM transactions WHERE status = 'Completed'
GROUP BY amount_band ORDER BY amount_band;

-- 4. Common descriptions
SELECT description, COUNT(*) AS transactions, ROUND(SUM(amount),0) AS total_amount
FROM transactions WHERE status = 'Completed'
GROUP BY description ORDER BY transactions DESC;

-- 5. Activity over time
SELECT YEAR(transaction_date) AS yr, COUNT(*) AS transactions,
       ROUND(SUM(amount),0) AS total_amount
FROM transactions WHERE status = 'Completed'
GROUP BY yr ORDER BY yr;

-- 6. Customer groups
SELECT c.segment, COUNT(*) AS transactions, ROUND(SUM(t.amount),0) AS total_amount,
       ROUND(SUM(t.amount)/COUNT(DISTINCT c.customer_id),0) AS amount_per_customer
FROM transactions t
JOIN accounts a  ON a.account_id = t.account_id
JOIN customers c ON c.customer_id = a.customer_id
WHERE t.status = 'Completed'
GROUP BY c.segment ORDER BY total_amount DESC;

-- 7. Effect on balances
SELECT CASE WHEN transaction_type IN ('Credit','Interest') THEN 'Money in'
            ELSE 'Money out' END AS flow,
       COUNT(*) AS transactions, ROUND(SUM(amount),0) AS total_amount
FROM transactions WHERE status = 'Completed'
GROUP BY flow;
