
USE uupms_db;

-- Check payment request
SELECT request_id, amount, status
FROM PaymentRequests
WHERE request_id = 2;

-- Check account balances
SELECT account_id, balance
FROM BankAccounts
WHERE account_id IN (1, 2)
ORDER BY account_id;

-- Check today's spending
SELECT user_id, usage_date, amount_spent
FROM DailyLimitUsage
WHERE user_id = 1
  AND usage_date = CURDATE();

-- Check transaction record
SELECT amount, status, reference_number
FROM Transactions
WHERE reference_number = 'UUPMS-REQ-ACCEPT-002';
