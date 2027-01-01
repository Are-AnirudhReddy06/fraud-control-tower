USE fraud_control_tower;
GO
CREATE OR ALTER VIEW warehouse.v_rule_flags AS
SELECT transaction_id, date_key, amount, is_fraud,
       CASE WHEN amount > 500 THEN 1 ELSE 0 END AS flag_large,
       CASE WHEN hour_no >= 22 OR hour_no < 4 THEN 1 ELSE 0 END AS flag_night
FROM warehouse.fact_transactions;
GO
-- Results for 2019 (design)
SELECT flag_large, flag_night,
       COUNT(*) AS payments,
       SUM(is_fraud) AS fraud_cases,
       AVG(100.0 * is_fraud) AS fraud_rate_pct,
       100.0 * SUM(is_fraud) / SUM(SUM(is_fraud)) OVER () AS share_of_fraud_pct,
       SUM(amount * is_fraud) AS fraud_amount
FROM warehouse.v_rule_flags
WHERE date_key < '2020-01-01'
GROUP BY flag_large, flag_night
ORDER BY fraud_rate_pct DESC;

-- Results for 2020 (test)
SELECT flag_large, flag_night,
       COUNT(*) AS payments,
       SUM(is_fraud) AS fraud_cases,
       AVG(100.0 * is_fraud) AS fraud_rate_pct,
       100.0 * SUM(is_fraud) / SUM(SUM(is_fraud)) OVER () AS share_of_fraud_pct,
       SUM(amount * is_fraud) AS fraud_amount
FROM warehouse.v_rule_flags
WHERE date_key >= '2020-01-01'
GROUP BY flag_large, flag_night
ORDER BY fraud_rate_pct DESC;

