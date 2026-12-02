USE uupms_db;

CALL SendMoney(
    1,
    2,
    999999.00,
    'UUPMS-TEST-FAIL-001',
    'Testing insufficient balance'
);
SELECT account_id, balance
FROM BankAccounts
WHERE account_id IN (1, 2)
ORDER BY account_id;
SELECT amount, status, reference_number
FROM Transactions
ORDER BY transaction_id DESC
LIMIT 5;