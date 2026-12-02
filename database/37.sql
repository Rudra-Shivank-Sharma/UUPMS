
USE uupms_db;

DROP PROCEDURE IF EXISTS DetectFraud;

DELIMITER $$

CREATE PROCEDURE DetectFraud()
BEGIN
    -- Rule 1: Large successful transactions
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

    -- Rule 2: Repeated transfers within 10 minutes
    INSERT INTO FraudFlags (
        transaction_id,
        reason,
        severity,
        reviewed,
        created_at
    )
    SELECT
        t1.transaction_id,
        'Repeated transfers: 3 or more within 10 minutes',
        'MEDIUM',
        FALSE,
        NOW()
    FROM Transactions t1
    WHERE t1.status = 'SUCCESS'
      AND (
          SELECT COUNT(*)
          FROM Transactions t2
          WHERE t2.sender_account = t1.sender_account
            AND t2.status = 'SUCCESS'
            AND t2.created_at BETWEEN
                t1.created_at - INTERVAL 10 MINUTE
                AND t1.created_at
      ) >= 3
      AND NOT EXISTS (
          SELECT 1
          FROM FraudFlags f
          WHERE f.transaction_id = t1.transaction_id
            AND f.reason =
                'Repeated transfers: 3 or more within 10 minutes'
      );
END$$

DELIMITER ;
CALL DetectFraud();

SELECT *
FROM FraudFlags
ORDER BY created_at DESC;
SHOW PROCEDURE STATUS
WHERE Db = 'uupms_db'
  AND Name = 'DetectFraud';