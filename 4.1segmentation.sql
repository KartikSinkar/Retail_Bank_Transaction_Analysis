-- Sprint 4.1: Customer Profile and Segmentation
USE retail_bank;

-- Q1. How do segments differ in size, income, credit score and age?
-- Insight: Student is largest (20%). Income and score are similar across segments.
SELECT segment, COUNT(*) AS customers, ROUND(COUNT(*)*100/(SELECT COUNT(*) FROM customers),1) AS pct,
 ROUND(AVG(annual_income),0) AS avg_income, ROUND(AVG(credit_score),0) AS avg_credit_score,
 ROUND(AVG(TIMESTAMPDIFF(YEAR,date_of_birth,CURDATE())),1) AS avg_age
FROM customers GROUP BY segment ORDER BY customers DESC;

-- Q2. How do income and credit score vary by age?
-- Insight: 55-64 has the highest score (698) and lowest income.
SELECT 
	CASE 	
			WHEN age<25 THEN '1. Under 25' 
            WHEN age<35 THEN '2. 25-34' 
            WHEN age<45 THEN '3. 35-44'
			WHEN age<55 THEN '4. 45-54' 
            WHEN age<65 THEN '5. 55-64' 
            ELSE '6. 65+' END AS age_group,
COUNT(*) AS customers, ROUND(AVG(annual_income),0) AS avg_income, ROUND(AVG(credit_score),0) AS avg_score
FROM (SELECT *, TIMESTAMPDIFF(YEAR,date_of_birth,CURDATE()) AS age FROM customers) t
GROUP BY age_group ORDER BY age_group;

-- Q3. Do income and credit score differ by gender?
-- Insight: Differences are small.
SELECT gender, COUNT(*) AS customers, ROUND(AVG(annual_income),0) AS avg_income, ROUND(AVG(credit_score),0) AS avg_score
FROM customers GROUP BY gender;

-- Q4. Which states have the most customers?
-- Insight: CA (92) and TX (58) lead.
SELECT state, COUNT(*) AS customers, ROUND(AVG(annual_income),0) AS avg_income, ROUND(AVG(credit_score),0) AS avg_score
FROM customers GROUP BY state ORDER BY customers DESC LIMIT 10;

-- Q5. Which cities have the most customers?
-- Insight: Customers are spread out; Omaha is highest with 15.
SELECT city, state, COUNT(*) AS customers, ROUND(AVG(annual_income),0) AS avg_income
FROM customers GROUP BY city, state ORDER BY customers DESC LIMIT 10;

-- Q6. How are customers spread across credit score bands?
-- Insight: 169 are 750+, 207 are below 650.
SELECT CASE WHEN credit_score>=750 THEN '1. Excellent (750+)' WHEN credit_score>=700 THEN '2. Good (700-749)'
 WHEN credit_score>=650 THEN '3. Fair (650-699)' ELSE '4. Poor (<650)' END AS credit_band,
 COUNT(*) AS customers, ROUND(AVG(annual_income),0) AS avg_income, MIN(credit_score), MAX(credit_score)
FROM customers GROUP BY credit_band ORDER BY credit_band;

-- Q7. Which segments are most and least active?
-- Insight: Student 84% vs Senior 65.8%.
SELECT segment, COUNT(*) AS total, SUM(is_active='Yes') AS active,
 ROUND(SUM(is_active='Yes')*100/COUNT(*),1) AS active_pct
FROM customers GROUP BY segment ORDER BY active_pct DESC;

-- Q8. How does KYC status relate to activity?
-- Insight: All 105 KYC-failed customers are inactive.
SELECT kyc_status, COUNT(*) AS customers, ROUND(COUNT(*)*100/(SELECT COUNT(*) FROM customers),1) AS pct,
 SUM(is_active='Yes') AS active_customers
FROM customers GROUP BY kyc_status ORDER BY customers DESC;

-- Q9. Does tenure affect activity and credit score?
-- Insight: Under 3 years is lowest (60%), but only 15 customers.
SELECT 
		CASE 
				WHEN yrs<3 THEN '1. Under 3 years' 
                WHEN yrs<5 THEN '2. 3-4 years'
				WHEN yrs<8 THEN '3. 5-7 years' 
                ELSE '4. 8+ years' 
                END AS tenure_group, COUNT(*) AS customers,
 ROUND(SUM(is_active='Yes')*100/COUNT(*),1) AS active_pct, ROUND(AVG(credit_score),0) AS avg_score
FROM (SELECT *, TIMESTAMPDIFF(YEAR,customer_since,CURDATE()) AS yrs FROM customers) t
GROUP BY tenure_group ORDER BY tenure_group;

-- Q10. Which segments hold the most accounts and balance?
-- Insight: Business leads; Premium is lowest per customer.
SELECT c.segment, COUNT(DISTINCT c.customer_id) AS customers, COUNT(a.account_id) AS accounts,
 ROUND(COUNT(a.account_id)/COUNT(DISTINCT c.customer_id),2) AS accounts_per_customer,
 ROUND(SUM(a.current_balance),0) AS total_balance,
 ROUND(SUM(a.current_balance)/COUNT(DISTINCT c.customer_id),0) AS balance_per_customer
FROM customers c LEFT JOIN accounts a ON a.customer_id=c.customer_id
GROUP BY c.segment ORDER BY total_balance DESC;