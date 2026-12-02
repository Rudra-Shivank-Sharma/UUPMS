
USE uupms_db;

INSERT INTO FraudFlags (
    transaction_id,
    reason,
    severity,
    reviewed,
    created_at
)
SELECT
    t.transaction_id,
    'Large transaction: amount is at least 10000',
    'HIGH',
    FALSE,
    NOW()
FROM Transactions t
WHERE t.status = 'SUCCESS'
  AND t.amount >= 10000
  AND NOT EXISTS (
      SELECT 1
      FROM FraudFlags f
      WHERE f.transaction_id = t.transaction_id
        AND f.reason =
            'Large transaction: amount is at least 10000'
  );

SELECT *
FROM FraudFlags
ORDER BY created_at DESC;
