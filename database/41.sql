USE uupms_db;

SHOW CREATE PROCEDURE SendMoney;
USE uupms_db;

SELECT
    user_id,
    daily_limit
FROM DailyLimits
ORDER BY user_id;
SELECT
    user_id,
    usage_date,
    amount_spent
FROM DailyLimitUsage
WHERE usage_date = CURDATE()
ORDER BY user_id;
USE uupms_db;

INSERT INTO DailyLimits (user_id, daily_limit)
VALUES (5, 5000.00)
ON DUPLICATE KEY UPDATE
    daily_limit = 5000.00;
SELECT user_id, daily_limit
FROM DailyLimits
WHERE user_id = 5;
USE uupms_db;

UPDATE BankAccounts
SET balance = 500.00
WHERE account_id = 4
  AND user_id = 5;
  SELECT account_id, user_id, balance
FROM BankAccounts
WHERE account_id = 4
  AND user_id = 5;
  USE uupms_db;

SELECT
    account_id,
    user_id,
    balance
FROM BankAccounts
WHERE account_id IN (1, 4)
ORDER BY account_id;
SELECT *
FROM DailyLimitUsage
WHERE user_id = 5
ORDER BY usage_date DESC;
USE uupms_db;

SELECT
    transaction_id,
    sender_account,
    receiver_account,
    amount,
    status,
    reference_number,
    created_at
FROM Transactions
ORDER BY transaction_id DESC
LIMIT 1;
SELECT account_id, user_id, balance
FROM BankAccounts
WHERE account_id IN (1, 4)
ORDER BY account_id;
USE uupms_db;

SELECT
    transaction_id,
    sender_account,
    receiver_account,
    amount,
    status,
    reference_number,
    created_at
FROM Transactions
ORDER BY transaction_id DESC
LIMIT 5;
