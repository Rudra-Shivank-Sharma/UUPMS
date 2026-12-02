
USE uupms_db;

CREATE OR REPLACE VIEW DailyTransactionSummary AS
SELECT
    DATE(created_at) AS transaction_date,
    COUNT(*) AS total_transactions,
    SUM(amount) AS total_amount,
    AVG(amount) AS average_amount
FROM Transactions
WHERE status = 'SUCCESS'
GROUP BY DATE(created_at);
SELECT *
FROM DailyTransactionSummary
ORDER BY transaction_date DESC;