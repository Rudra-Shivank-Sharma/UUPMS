
USE uupms_db;

SELECT *
FROM FraudFlags
ORDER BY created_at DESC;

SELECT
    transaction_id,
    amount,
    status,
    CASE
        WHEN amount >= 10000 AND status = 'SUCCESS'
        THEN 'HIGH'
        ELSE 'NOT FLAGGED'
    END AS fraud_check
FROM Transactions
ORDER BY transaction_id DESC;
