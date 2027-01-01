USE fraud_control_tower;
GO
DROP TABLE IF EXISTS staging.transactions;

SELECT
    trans_num AS transaction_id,
    TRY_CONVERT(DATETIME2(0), trans_date_trans_time, 120) AS transaction_time,
    HASHBYTES('SHA2_256', cc_num) AS card_key,
    RIGHT(cc_num, 4) AS card_last4,
    REPLACE(merchant, 'fraud_', '') AS merchant,
    category,
    TRY_CONVERT(DECIMAL(12,2), amt) AS amount,
    gender, city, state, job,
    TRY_CONVERT(DATE, dob, 23) AS birth_date,
    TRY_CONVERT(FLOAT, lat) AS customer_lat,
    TRY_CONVERT(FLOAT, [long]) AS customer_long,
    TRY_CONVERT(FLOAT, merch_lat) AS merchant_lat,
    TRY_CONVERT(FLOAT, merch_long) AS merchant_long,
    TRY_CONVERT(TINYINT, is_fraud) AS is_fraud
INTO staging.transactions
FROM raw.transactions;
GO
-- Data check
SELECT COUNT(*) AS total_rows,
       COUNT(DISTINCT transaction_id) AS unique_ids,
       SUM(CASE WHEN is_fraud = 1 THEN 1 ELSE 0 END) AS fraud_rows,
       SUM(CASE WHEN transaction_time IS NULL
                  OR amount IS NULL
                  OR birth_date IS NULL THEN 1 ELSE 0 END) AS bad_rows
FROM staging.transactions;
