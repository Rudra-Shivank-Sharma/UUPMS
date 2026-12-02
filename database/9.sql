USE uupms_db;

CALL SendMoney(
    1,
    2,
    500.00,
    'UUPMS-DEMO-0002',
    'Testing stored procedure'
);
SELECT
    u.name,
    ba.account_id,
    ba.balance
FROM Users u
JOIN BankAccounts ba
    ON u.user_id = ba.user_id
WHERE ba.account_id IN (1, 2)
ORDER BY ba.account_id;
SELECT
    transaction_id,
    sender_account,
    receiver_account,
    amount,
    status,
    reference_number
FROM Transactions
ORDER BY transaction_id DESC
LIMIT 5;