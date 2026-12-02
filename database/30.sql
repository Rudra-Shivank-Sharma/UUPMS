
USE uupms_db;

-- 1. Check request 2
SELECT
    request_id,
    requester_user_id,
    payer_user_id,
    amount,
    status,
    expires_at
FROM PaymentRequests
WHERE request_id = 2;

-- 2. Check account balances
SELECT
    account_id,
    user_id,
    balance,
    status
FROM BankAccounts
WHERE user_id IN (1, 2)
ORDER BY account_id;

-- 3. Check today's daily usage
SELECT
    user_id,
    usage_date,
    amount_spent
FROM DailyLimitUsage
WHERE usage_date = CURDATE()
  AND user_id IN (1, 2);

USE uupms_db;

CALL AcceptPaymentRequest(
    2,
    1,
    'UUPMS-REQ-ACCEPT-002'
);

-- 1. Check request status
SELECT request_id, amount, status
FROM PaymentRequests
WHERE request_id = 2;

-- 2. Check balances
SELECT account_id, balance
FROM BankAccounts
WHERE account_id IN (1, 2)
ORDER BY account_id;

-- 3. Check daily usage
SELECT user_id, usage_date, amount_spent
FROM DailyLimitUsage
WHERE user_id = 1
  AND usage_date = CURDATE();

-- 4. Check the payment record
SELECT amount, status, reference_number
FROM Transactions
WHERE reference_number = 'UUPMS-REQ-ACCEPT-002';
