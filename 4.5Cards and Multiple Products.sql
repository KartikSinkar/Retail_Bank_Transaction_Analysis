-- Sprint 4.5: Cards and Multiple Products
USE retail_bank;

-- Q1. Card types
SELECT card_type, COUNT(*) AS cards, SUM(is_active='Yes') AS active_cards,
       ROUND(SUM(credit_limit),0) AS total_limit, ROUND(SUM(outstanding_balance),0) AS outstanding,
       ROUND(AVG(reward_points),0) AS avg_reward_points
FROM cards GROUP BY card_type ORDER BY cards DESC;

-- Q2. Active vs inactive
SELECT is_active, COUNT(*) AS cards, SUM(is_active='Yes') AS active_cards,
       ROUND(SUM(credit_limit),0) AS total_limit, ROUND(SUM(outstanding_balance),0) AS outstanding,
       ROUND(AVG(reward_points),0) AS avg_reward_points
FROM cards GROUP BY is_active ORDER BY cards DESC;

-- Q3. Networks
SELECT network, COUNT(*) AS cards, SUM(is_active='Yes') AS active_cards,
       ROUND(SUM(credit_limit),0) AS total_limit, ROUND(SUM(outstanding_balance),0) AS outstanding,
       ROUND(AVG(reward_points),0) AS avg_reward_points
FROM cards GROUP BY network ORDER BY cards DESC;

-- Q4. Credit limit use (credit cards)
SELECT CASE WHEN outstanding_balance/credit_limit < 0.3 THEN '1. Under 30%'
            WHEN outstanding_balance/credit_limit < 0.7 THEN '2. 30-69%'
            WHEN outstanding_balance <= credit_limit THEN '3. 70-100%' ELSE '4. Over limit' END AS utilisation,
       COUNT(*) AS cards, ROUND(SUM(outstanding_balance),0) AS outstanding
FROM cards WHERE card_type='Credit' AND credit_limit>0 GROUP BY utilisation ORDER BY utilisation;

-- Q5. Expired cards still marked active
SELECT COUNT(*) AS expired_but_active FROM cards WHERE expiry_date < CURDATE() AND is_active='Yes';

-- Q6. Cards per account
SELECT cards_held, COUNT(*) AS accounts
FROM (SELECT a.account_id, COUNT(k.card_id) AS cards_held
      FROM accounts a LEFT JOIN cards k ON k.account_id=a.account_id GROUP BY a.account_id) x
GROUP BY cards_held ORDER BY cards_held;

-- Q7. Cards on closed accounts
SELECT a.status, COUNT(*) AS cards, SUM(k.is_active='Yes') AS active_cards,
       ROUND(SUM(k.outstanding_balance),0) AS outstanding
FROM cards k JOIN accounts a ON a.account_id=k.account_id GROUP BY a.status;

-- Q8. How many product types does each customer use?
WITH prod AS (
    SELECT c.customer_id, c.first_name, c.last_name, c.segment,
        (SELECT COUNT(*) FROM accounts a WHERE a.customer_id=c.customer_id) AS accounts,
        (SELECT COUNT(*) FROM cards k JOIN accounts a ON a.account_id=k.account_id
          WHERE a.customer_id=c.customer_id) AS cards,
        (SELECT COUNT(*) FROM loans l WHERE l.customer_id=c.customer_id) AS loans
    FROM customers c)
SELECT (accounts>0)+(cards>0)+(loans>0) AS product_types, COUNT(*) AS customers
FROM prod GROUP BY product_types ORDER BY product_types;

-- Q9. Which product combinations are common?
WITH prod AS (
    SELECT c.customer_id, c.first_name, c.last_name, c.segment,
        (SELECT COUNT(*) FROM accounts a WHERE a.customer_id=c.customer_id) AS accounts,
        (SELECT COUNT(*) FROM cards k JOIN accounts a ON a.account_id=k.account_id
          WHERE a.customer_id=c.customer_id) AS cards,
        (SELECT COUNT(*) FROM loans l WHERE l.customer_id=c.customer_id) AS loans
    FROM customers c)
SELECT IF(accounts>0,'Yes','No') AS has_account, IF(cards>0,'Yes','No') AS has_card,
       IF(loans>0,'Yes','No') AS has_loan, COUNT(*) AS customers
FROM prod GROUP BY has_account, has_card, has_loan ORDER BY customers DESC;

-- Q10. Top customers using all three products
WITH prod AS (
    SELECT c.customer_id, c.first_name, c.last_name, c.segment,
        (SELECT COUNT(*) FROM accounts a WHERE a.customer_id=c.customer_id) AS accounts,
        (SELECT COUNT(*) FROM cards k JOIN accounts a ON a.account_id=k.account_id
          WHERE a.customer_id=c.customer_id) AS cards,
        (SELECT COUNT(*) FROM loans l WHERE l.customer_id=c.customer_id) AS loans
    FROM customers c)
SELECT * FROM prod WHERE accounts>0 AND cards>0 AND loans>0
ORDER BY accounts+cards+loans DESC LIMIT 10;

-- Q11. Do cardholders with defaulted or arrears loans also owe on credit cards?
SELECT CASE WHEN EXISTS (SELECT 1 FROM loans l WHERE l.customer_id=a.customer_id
                          AND l.loan_status IN ('Defaulted','In Arrears'))
            THEN 'Has problem loan' ELSE 'No problem loan' END AS loan_group,
       COUNT(*) AS credit_cards, COUNT(DISTINCT a.customer_id) AS customers,
       ROUND(AVG(k.outstanding_balance),0) AS avg_card_outstanding,
       ROUND(SUM(k.outstanding_balance)*100/SUM(k.credit_limit),1) AS utilisation_pct
FROM cards k JOIN accounts a ON a.account_id=k.account_id
WHERE k.card_type='Credit' GROUP BY loan_group;