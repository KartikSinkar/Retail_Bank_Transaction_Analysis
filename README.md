# Retail Banking Transaction Analysis

A **MySQL business analytics project** focused on understanding customer profiles, account activity, transaction behaviour, loan repayment performance, and card usage in a retail banking environment.

## Project Overview

Retail banks manage customers, accounts, cards, loans, and thousands of transactions across multiple branches. In this project, I worked from a Data Analyst's perspective to organize banking data into a relational database and use SQL to answer practical business questions.

The goal was to turn raw banking data into information that can help teams understand customer segments, monitor banking activity, review loan repayments, and identify product usage patterns.

## Project Workflow

The project was completed through the following stages:

**1. Business Understanding**
- Understood the retail banking business requirements and objectives.
- Identified the key areas of analysis, including customers, accounts, transactions, loans, and cards.

**2. Database Design & Setup**
- Studied the Entity Relationship (ER) diagram to understand table relationships.
- Created the MySQL database and tables.
- Defined primary keys, foreign keys, and appropriate constraints.

**3. Data Import & Exploration**
- Imported the banking datasets into their respective tables.
- Verified the imported records and explored the database structure.
- Performed basic analysis to understand the available data.

**4. Objective-Based SQL Analysis**
- Analysed customer profiles and segmentation.
- Examined account usage and branch activity.
- Investigated transaction patterns and customer behaviour.
- Evaluated loan performance and repayment behaviour.
- Analysed card usage and engagement across banking products.

**5. Insights & Business Understanding**
- Interpreted query results to identify meaningful patterns and trends.
- Connected the findings with the original business objectives.
- Derived insights to support better understanding of customer behaviour and banking operations.

## Tools & Technologies

- **MySQL** – database creation, data management, joins, aggregations, and analysis
- **SQL** – filtering, grouping, sorting, conditional logic, subqueries, and CTEs
- **Relational Database Concepts** – primary keys, foreign keys, and table relationships

## Database Structure

The database contains seven related tables:

| Table | Records | Purpose |
|---|---:|---|
| `customers` | 500 | Customer details, segment, income, credit score, KYC and activity |
| `accounts` | 700 | Account type, branch, balance, interest rate and status |
| `branches` | 40 | Branch location, region and employee information |
| `loans` | 300 | Loan type, principal, interest rate, status and outstanding balance |
| `loan_payments` | 2,000 | Scheduled and paid amounts, delays, penalties and payment method |
| `cards` | 600 | Card type, network, credit limit, outstanding balance and reward points |
| `transactions` | 5,000 | Transaction date, type, amount, channel and status |

### Entity Relationship Diagram

The ER diagram below shows how the seven tables connect through primary and foreign keys.

![Retail Banking Database ER Diagram](assets/retail-banking-erd.png)

## What I Analysed

I organized the analysis around five business objectives:

1. **Customer Profile & Segmentation** – compared customer segments, demographics, locations, income, credit scores, KYC status and activity.
2. **Account Usage & Branch Activity** – examined account types, balances, customer account ownership, branch activity and account status.
3. **Transaction Patterns** – analysed transaction types, channels, amounts, descriptions, activity over time and money inflow/outflow.
4. **Loan Performance & Repayment Behaviour** – reviewed loan types and statuses, outstanding balances, late or missed payments, penalties, and repayment patterns across branches and loan types.
5. **Card Usage & Product Engagement** – compared card types, networks, active status, credit utilisation and reward points; also explored customers using multiple banking products.

## SQL Concepts Used

- `SELECT`, `WHERE`, `ORDER BY`, `GROUP BY` and `HAVING`
- Aggregate functions such as `COUNT()`, `SUM()`, `AVG()`, `MIN()` and `MAX()`
- `INNER JOIN` and `LEFT JOIN` across related tables
- `CASE` statements for categorization
- Subqueries and Common Table Expressions (CTEs)
- Conditional aggregation and percentage calculations
- Date-based analysis and business-rule checks

## Key Dataset Checks

The initial data exploration includes checks such as total customers and accounts, available account and transaction types, active customers, total completed transaction value, loan types, total loans, card types, and total outstanding loan balance.

These checks help validate the imported data and provide a starting point for deeper analysis.

## Repository Structure

```text
Retail_Bank_Transaction_Analysis/
│
├── Setup.sql
├── DataExporation.sql
├── 4.1segmentation.sql
├── 4.2Understand Account Usage.sql
├── 4.3Analyze Transaction Patterns.sql
├── 4.4 Evaluate Loan Performance.sql
├── 4.5Cards and Multiple Products.sql
│
└── assets/
    └── retail-banking-erd.png
```
## Project Outcome

This project helped me practise translating business requirements into analytical questions, understanding a relational data model, creating and loading a MySQL database, writing SQL queries across multiple tables, and interpreting results in a business context.

It demonstrates how SQL can be used to investigate customer behaviour, banking operations, transaction activity, loan repayment patterns, and product engagement.

---

**Project focus:** Data Analysis | SQL | MySQL | Retail Banking
