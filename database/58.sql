-- 1. Verify balances are unchanged
SELECT account_id, balance
FROM BankAccounts
WHERE account_id IN (1, 4);

-- 2. Verify failed transaction wasn't inserted
SELECT *
FROM Transactions
WHERE reference_number = 'UUPMS-FAIL-TEST-001';

-- 3. Verify daily usage is unchanged
SELECT user_id, usage_date, amount_spent
FROM DailyLimitUsage
WHERE user_id = 5
AND usage_date = CURDATE();
CALL SendMoney(
    4,
    1,
    5000.00,
    'UUPMS-LIMIT-TEST-001',
    'Daily limit test'
);
SELECT
    ba.account_id,
    ba.user_id,
    ba.balance,
    ba.status,
    dl.daily_limit,
    COALESCE(dlu.amount_spent, 0) AS amount_spent
FROM BankAccounts ba
JOIN DailyLimits dl
    ON ba.user_id = dl.user_id
LEFT JOIN DailyLimitUsage dlu
    ON ba.user_id = dlu.user_id
    AND dlu.usage_date = CURDATE()
WHERE ba.status = 'ACTIVE';
CALL SendMoney(
    2,
    1,
    5001.00,
    'UUPMS-LIMIT-TEST-002',
    'Daily limit exceeded test'
);
SELECT account_id, balance
FROM BankAccounts
WHERE account_id IN (1, 2);
SELECT *
FROM Transactions
WHERE reference_number = 'UUPMS-LIMIT-TEST-002';
SELECT user_id, usage_date, amount_spent
FROM DailyLimitUsage
WHERE user_id = 2
AND usage_date = CURDATE();
SELECT account_id, user_id, balance, status
FROM BankAccounts
ORDER BY account_id;
UPDATE BankAccounts
SET status = 'INACTIVE'
WHERE account_id = 3;