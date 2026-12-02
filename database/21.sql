USE uupms_db;

SELECT account_id, balance
FROM BankAccounts
WHERE account_id IN (1, 2)
ORDER BY account_id;
SELECT user_id, usage_date, amount_spent
FROM DailyLimitUsage
WHERE user_id = 1
  AND usage_date = CURDATE();
  SELECT amount, status, reference_number
FROM Transactions
WHERE reference_number = 'UUPMS-LIMIT-TEST-001';
USE uupms_db;

-- 1. Check today's date according to MySQL
SELECT NOW() AS mysql_time, CURDATE() AS mysql_date;

-- 2. Check daily spending records
SELECT *
FROM DailyLimitUsage
ORDER BY usage_date DESC, user_id;

-- 3. Check recent successful transfers
SELECT
    reference_number,
    sender_account,
    amount,
    status,
    created_at
FROM Transactions
ORDER BY created_at DESC
LIMIT 10;
USE uupms_db;

SELECT
    user_id,
    usage_date,
    amount_spent
FROM DailyLimitUsage
ORDER BY usage_date DESC, user_id;
SELECT
    DATE(created_at) AS transaction_date,
    SUM(amount) AS total_transferred
FROM Transactions
WHERE status = 'SUCCESS'
GROUP BY DATE(created_at)
ORDER BY transaction_date DESC;
USE uupms_db;

CALL SendMoney(
    1,
    2,
    1500.00,
    'UUPMS-LIMIT-TEST-002',
    'Testing daily limit rejection'
);
-- 1. Balances should remain unchanged
SELECT account_id, balance
FROM BankAccounts
WHERE account_id IN (1, 2)
ORDER BY account_id;

-- 2. Today's usage should remain ₹4,000
SELECT user_id, usage_date, amount_spent
FROM DailyLimitUsage
WHERE user_id = 1
  AND usage_date = CURDATE();

-- 3. The rejected transfer should not be recorded as successful
SELECT *
FROM Transactions
WHERE reference_number = 'UUPMS-LIMIT-TEST-002';