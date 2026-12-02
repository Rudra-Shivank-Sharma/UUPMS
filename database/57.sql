SELECT
    account_id,
    user_id,
    balance,
    status
FROM BankAccounts
WHERE account_id IN (1, 4);

SELECT
    user_id,
    daily_limit,
    created_at
FROM DailyLimits
WHERE user_id = 5;

SELECT
    user_id,
    usage_date,
    amount_spent
FROM DailyLimitUsage
WHERE user_id = 5
AND usage_date = CURDATE();
CALL SendMoney(
    4,
    1,
    10.00,
    'UUPMS-SEND-TEST-001',
    'Testing SendMoney procedure'
);
SELECT account_id, user_id, balance
FROM BankAccounts
WHERE account_id IN (1, 4);
SELECT *
FROM Transactions
WHERE reference_number = 'UUPMS-SEND-TEST-001';
SELECT *
FROM DailyLimitUsage
WHERE user_id = 5
AND usage_date = CURDATE();
SELECT *
FROM AccountAudit
WHERE account_id IN (1, 4)
ORDER BY audit_id DESC
LIMIT 5;
CALL SendMoney(
    4,
    1,
    500.00,
    'UUPMS-FAIL-TEST-001',
    'Insufficient balance test'
);