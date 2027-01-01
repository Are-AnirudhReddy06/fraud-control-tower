USE fraud_control_tower;
GO
CREATE OR ALTER VIEW warehouse.v_review_queue AS
SELECT f.transaction_id, f.transaction_time, c.card_last4,
       m.merchant, m.category, f.amount,
       'Large + late night' AS reason
FROM warehouse.fact_transactions AS f
JOIN warehouse.dim_customer AS c ON c.customer_key = f.customer_key
JOIN warehouse.dim_merchant AS m ON m.merchant_key = f.merchant_key
WHERE f.amount > 500
  AND (f.hour_no >= 22 OR f.hour_no < 4)
  AND f.date_key >= '2020-01-01';
GO

SELECT COUNT(*) AS queue_count
FROM warehouse.v_review_queue;
