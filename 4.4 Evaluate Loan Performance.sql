USE retail_bank;

-- Q1. Loan types
SELECT l.loan_type, COUNT(*) AS loans, ROUND(SUM(l.principal_amount),0) AS total_principal,
       ROUND(AVG(l.principal_amount),0) AS avg_principal, ROUND(SUM(l.outstanding_balance),0) AS outstanding,
       ROUND(AVG(l.interest_rate),2) AS avg_rate
FROM loans l GROUP BY l.loan_type ORDER BY total_principal DESC;

-- Q2. Loan purpose
SELECT l.purpose, COUNT(*) AS loans, ROUND(SUM(l.principal_amount),0) AS total_principal,
       ROUND(AVG(l.principal_amount),0) AS avg_principal, ROUND(SUM(l.outstanding_balance),0) AS outstanding,
       ROUND(AVG(l.interest_rate),2) AS avg_rate
FROM loans l GROUP BY l.purpose ORDER BY total_principal DESC;

-- Q3. Loan statuses
SELECT l.loan_status, COUNT(*) AS loans, ROUND(SUM(l.principal_amount),0) AS total_principal,
       ROUND(AVG(l.principal_amount),0) AS avg_principal, ROUND(SUM(l.outstanding_balance),0) AS outstanding,
       ROUND(AVG(l.interest_rate),2) AS avg_rate
FROM loans l GROUP BY l.loan_status ORDER BY total_principal DESC;

-- Q4. Loans with the most repayment delays
SELECT l.loan_id, l.customer_id, l.loan_type, l.loan_status, COUNT(*) AS late_payments,
       MAX(p.days_late) AS max_days_late, ROUND(SUM(p.penalty),0) AS penalty
FROM loans l JOIN loan_payments p ON p.loan_id = l.loan_id
WHERE p.days_late > 0
GROUP BY l.loan_id, l.customer_id, l.loan_type, l.loan_status
ORDER BY late_payments DESC, max_days_late DESC LIMIT 10;

-- Q5. Penalties and late payments by delay length
SELECT CASE WHEN days_late=0 THEN '1. No delay days recorded' WHEN days_late<=30 THEN '2. 1-30 days'
            WHEN days_late<=60 THEN '3. 31-60 days' ELSE '4. Over 60 days' END AS delay_band,
       COUNT(*) AS payments, ROUND(SUM(penalty),0) AS total_penalty, ROUND(AVG(penalty),0) AS avg_penalty
FROM loan_payments GROUP BY delay_band ORDER BY delay_band;

-- Q6. Payment status
SELECT status, COUNT(*) AS payments, ROUND(SUM(scheduled_amount),0) AS scheduled, ROUND(SUM(paid_amount),0) AS paid,
       SUM(days_late>0) AS late, ROUND(SUM(penalty),0) AS penalty
FROM loan_payments GROUP BY status ORDER BY payments DESC;

-- Q7. Repayment by loan type
SELECT l.loan_type, SUM(p.payments) AS payments, SUM(p.late) AS late_payments,
       ROUND(SUM(p.late)*100/SUM(p.payments),1) AS late_pct, ROUND(SUM(p.penalty),0) AS penalty,
       SUM(p.missed) AS missed_payments, ROUND(SUM(p.missed)*100/SUM(p.payments),1) AS missed_pct
FROM loans l 
JOIN (SELECT loan_id, COUNT(*) AS payments, SUM(days_late>0) AS late, SUM(status='Missed') AS missed, SUM(penalty) AS penalty FROM loan_payments GROUP BY loan_id) p ON p.loan_id = l.loan_id
GROUP BY l.loan_type ORDER BY late_pct DESC;

-- Q8. Repayment by branch
SELECT b.branch_id, b.branch_name, SUM(p.payments) AS payments, SUM(p.late) AS late_payments,
       ROUND(SUM(p.late)*100/SUM(p.payments),1) AS late_pct, ROUND(SUM(p.penalty),0) AS penalty,
       SUM(p.missed) AS missed_payments, ROUND(SUM(p.missed)*100/SUM(p.payments),1) AS missed_pct
FROM loans l JOIN branches b ON b.branch_id = l.branch_id
JOIN (SELECT loan_id, COUNT(*) AS payments, SUM(days_late>0) AS late, SUM(status='Missed') AS missed, SUM(penalty) AS penalty FROM loan_payments GROUP BY loan_id) p ON p.loan_id = l.loan_id
GROUP BY b.branch_id, b.branch_name ORDER BY late_pct DESC LIMIT 10;

-- Q9. Payment methods
SELECT payment_method, COUNT(*) AS payments, ROUND(SUM(paid_amount),0) AS total_paid,
       SUM(days_late>0) AS late_payments, ROUND(SUM(days_late>0)*100/COUNT(*),1) AS late_pct
FROM loan_payments GROUP BY payment_method ORDER BY payments DESC;