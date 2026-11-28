-- Drop existing views cleanly so column names and order can be updated
DROP VIEW IF EXISTS vw_segment_churn_summary CASCADE;
DROP VIEW IF EXISTS vw_customer_features CASCADE;

-- 1. Customer-level behavioral & risk feature engineering view (PII-free)
CREATE VIEW vw_customer_features AS
SELECT
    customerid AS customer_id,
    geography,
    gender,
    age,
    CASE
        WHEN age < 30 THEN '18-29 (Young Adult)'
        WHEN age BETWEEN 30 AND 44 THEN '30-44 (Prime Working)'
        WHEN age BETWEEN 45 AND 59 THEN '45-59 (Senior Career)'
        ELSE '60+ (Retirement)'
    END AS age_group,
    tenure,
    CASE
        WHEN tenure <= 2 THEN 'New (0-2 yrs)'
        WHEN tenure BETWEEN 3 AND 6 THEN 'Established (3-6 yrs)'
        ELSE 'Loyal (7+ yrs)'
    END AS tenure_cohort,
    creditscore AS credit_score,
    CASE
        WHEN creditscore < 580 THEN 'Poor'
        WHEN creditscore BETWEEN 580 AND 669 THEN 'Fair'
        WHEN creditscore BETWEEN 670 AND 739 THEN 'Good'
        ELSE 'Excellent'
    END AS credit_tier,
    ROUND(balance::numeric, 2) AS balance,
    ROUND(estimated_salary::numeric, 2) AS estimated_salary,
    CASE
        WHEN estimated_salary > 0 THEN ROUND((balance / estimated_salary)::numeric, 2)
        ELSE 0
    END AS balance_to_salary_ratio,
    (balance = 0) AS is_zero_balance,
    num_of_products AS num_products,
    (num_of_products = 1) AS is_single_product_risk,
    (has_credit_card = 1) AS has_credit_card,
    (is_active_member = 1) AS is_active_member,
    CASE
        WHEN is_active_member = 0 AND balance > 100000 THEN 'High-Value Flight Risk'
        WHEN is_active_member = 0 AND num_of_products = 1 THEN 'Dormant Single-Product'
        WHEN num_of_products >= 3 THEN 'Over-Bundled Churn Risk'
        WHEN is_active_member = 1 AND num_of_products = 2 THEN 'Core Retained Segment'
        ELSE 'Standard Monitor'
    END AS retention_segment,
    churn AS is_churned
FROM customers;

-- 2. Executive KPI summary view for Product & Marketing teams
CREATE VIEW vw_segment_churn_summary AS
SELECT
    geography,
    retention_segment,
    num_products,
    is_active_member,
    COUNT(*) AS total_customers,
    SUM(is_churned) AS churned_customers,
    ROUND(100.0 * SUM(is_churned) / COUNT(*), 2) AS churn_rate_pct,
    ROUND(AVG(balance), 2) AS avg_balance,
    ROUND(AVG(balance_to_salary_ratio), 2) AS avg_balance_to_salary
FROM vw_customer_features
GROUP BY geography, retention_segment, num_products, is_active_member
ORDER BY churned_customers DESC;