
USE uupms_db;

SELECT
    t1.transaction_id,
    t1.sender_account,
    t1.amount,
    t1.created_at,
    COUNT(t2.transaction_id) AS transfers_in_10_minutes
FROM Transactions t1
JOIN Transactions t2
    ON t1.sender_account = t2.sender_account
   AND t2.status = 'SUCCESS'
   AND t2.created_at BETWEEN
       t1.created_at - INTERVAL 10 MINUTE
       AND t1.created_at
WHERE t1.status = 'SUCCESS'
GROUP BY
    t1.transaction_id,
    t1.sender_account,
    t1.amount,
    t1.created_at
HAVING COUNT(t2.transaction_id) >= 3
ORDER BY t1.created_at DESC;
