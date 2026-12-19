-- Sprint 4.2: Account Usage and Branch Activity
USE retail_bank;

-- Q1. How do account types differ in number and balance?
SELECT account_type, COUNT(*) AS accounts, ROUND(SUM(current_balance),0) AS total_balance,
       ROUND(AVG(current_balance),0) AS avg_balance, ROUND(AVG(overdraft_limit),0) AS avg_overdraft
FROM accounts GROUP BY account_type ORDER BY total_balance DESC;

-- Q2. Which account types are used the most?
SELECT a.account_type, COUNT(*) AS accounts, SUM(t.txns) AS transactions,
       ROUND(SUM(t.txns)/COUNT(*),1) AS txns_per_account, ROUND(SUM(t.completed_amt),0) AS completed_amount
FROM accounts a LEFT JOIN (SELECT account_id, COUNT(*) AS txns, SUM(CASE WHEN status='Completed' THEN amount ELSE 0 END) AS completed_amt FROM transactions GROUP BY account_id) t ON t.account_id = a.account_id
GROUP BY a.account_type ORDER BY txns_per_account DESC;

-- Q3. How do interest rates differ across account types?
SELECT account_type, MIN(interest_rate) AS min_rate, ROUND(AVG(interest_rate),2) AS avg_rate,
       MAX(interest_rate) AS max_rate
FROM accounts GROUP BY account_type ORDER BY avg_rate DESC;

-- Q4. How do active and closed accounts differ?
SELECT a.status, COUNT(*) AS accounts, ROUND(AVG(a.current_balance),0) AS avg_balance,
       ROUND(SUM(a.current_balance),0) AS total_balance, ROUND(AVG(IFNULL(t.txns,0)),1) AS avg_txns,
       SUM(a.close_date IS NOT NULL) AS with_close_date
FROM accounts a LEFT JOIN (SELECT account_id, COUNT(*) AS txns, SUM(CASE WHEN status='Completed' THEN amount ELSE 0 END) AS completed_amt FROM transactions GROUP BY account_id) t ON t.account_id = a.account_id
GROUP BY a.status;

-- Q5. Which account types have the highest closure rate?
SELECT account_type, COUNT(*) AS accounts, SUM(status='Closed') AS closed,
       ROUND(SUM(status='Closed')*100/COUNT(*),1) AS closed_pct
FROM accounts GROUP BY account_type ORDER BY closed_pct DESC;

-- Q6. Which customers transact the most?
SELECT c.customer_id, CONCAT(c.first_name,' ',c.last_name) AS customer, c.segment,
       COUNT(DISTINCT a.account_id) AS accounts, COUNT(t.transaction_id) AS transactions
FROM customers c
JOIN accounts a ON a.customer_id = c.customer_id
JOIN transactions t ON t.account_id = a.account_id
GROUP BY c.customer_id, customer, c.segment ORDER BY transactions DESC LIMIT 10;

-- Q7. How many customers hold 0, 1, 2 or more accounts?
SELECT accounts_held, COUNT(*) AS customers
FROM (SELECT c.customer_id, COUNT(a.account_id) AS accounts_held
      FROM customers c LEFT JOIN accounts a ON a.customer_id = c.customer_id
      GROUP BY c.customer_id) x
GROUP BY accounts_held ORDER BY accounts_held;

-- Q8. Which branches have the most accounts, balance and activity?
SELECT b.branch_id, b.branch_name, COUNT(a.account_id) AS accounts,
       ROUND(SUM(a.current_balance),0) AS total_balance, SUM(t.txns) AS transactions
FROM branches b
JOIN accounts a ON a.branch_id = b.branch_id
LEFT JOIN (SELECT account_id, COUNT(*) AS txns, SUM(CASE WHEN status='Completed' THEN amount ELSE 0 END) AS completed_amt FROM transactions GROUP BY account_id) t ON t.account_id = a.account_id
GROUP BY b.branch_id, b.branch_name ORDER BY transactions DESC;

-- Q9. How do regions compare?
SELECT b.region, COUNT(DISTINCT b.branch_id) AS branches, COUNT(a.account_id) AS accounts,
       ROUND(SUM(a.current_balance),0) AS total_balance, SUM(t.txns) AS transactions,
       ROUND(SUM(t.txns)/COUNT(DISTINCT b.branch_id),0) AS txns_per_branch
FROM branches b
JOIN accounts a ON a.branch_id = b.branch_id
LEFT JOIN (SELECT account_id, COUNT(*) AS txns, SUM(CASE WHEN status='Completed' THEN amount ELSE 0 END) AS completed_amt FROM transactions GROUP BY account_id) t ON t.account_id = a.account_id
GROUP BY b.region ORDER BY total_balance DESC;

-- Q10. What happens to transactions by channel and status?
SELECT channel, COUNT(*) AS transactions, SUM(status='Completed') AS completed, SUM(status='Failed') AS failed,
       ROUND(SUM(status='Failed')*100/COUNT(*),1) AS failed_pct
FROM transactions GROUP BY channel ORDER BY transactions DESC;

-- Q11. Do closed accounts have transactions after their close date?
SELECT COUNT(*) AS txns_after_closure, COUNT(DISTINCT a.account_id) AS accounts_affected
FROM accounts a JOIN transactions t ON t.account_id = a.account_id
WHERE t.transaction_date > a.close_date;