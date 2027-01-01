USE fraud_control_tower;
GO
DROP TABLE IF EXISTS warehouse.fact_transactions,
    warehouse.dim_customer, warehouse.dim_merchant,
    warehouse.dim_date;

-- One row per card
WITH ranked AS (
    SELECT *, ROW_NUMBER() OVER (
        PARTITION BY card_key
        ORDER BY transaction_time DESC) AS rn
    FROM staging.transactions
)
SELECT ROW_NUMBER() OVER (ORDER BY card_key) AS customer_key,
       card_key, card_last4, gender, birth_date, city, state, job
INTO warehouse.dim_customer
FROM ranked
WHERE rn = 1;

-- One row per merchant and category
SELECT ROW_NUMBER() OVER (ORDER BY merchant, category) AS merchant_key,
       merchant, category
INTO warehouse.dim_merchant
FROM (SELECT DISTINCT merchant, category
      FROM staging.transactions) AS m;

-- One row per day
SELECT date_key,
       YEAR(date_key) AS year_no,
       MONTH(date_key) AS month_no,
       DATENAME(WEEKDAY, date_key) AS weekday_name
INTO warehouse.dim_date
FROM (SELECT DISTINCT CAST(transaction_time AS DATE) AS date_key
      FROM staging.transactions) AS d;

-- Payments
SELECT s.transaction_id, c.customer_key, m.merchant_key,
       CAST(s.transaction_time AS DATE) AS date_key,
       s.transaction_time,
       DATEPART(HOUR, s.transaction_time) AS hour_no,
       s.amount, s.is_fraud
INTO warehouse.fact_transactions
FROM staging.transactions AS s
JOIN warehouse.dim_customer AS c ON c.card_key = s.card_key
JOIN warehouse.dim_merchant AS m
    ON m.merchant = s.merchant AND m.category = s.category;
GO
-- Totals check: both results should match
SELECT COUNT(*) AS row_count, SUM(amount) AS total
FROM warehouse.fact_transactions;

SELECT COUNT(*) AS row_count, SUM(amount) AS total
FROM staging.transactions;
