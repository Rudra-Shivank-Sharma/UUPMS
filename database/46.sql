SELECT
    account_id,
    user_id,
    bank_name,
    account_number,
    balance,
    account_status
FROM BankAccounts
ORDER BY account_id;
DESCRIBE BankAccounts;
SELECT
    account_id,
    user_id,
    bank_id,
    account_number,
    balance,
    account_type,
    status
FROM BankAccounts
ORDER BY account_id;
DESCRIBE Transactions;
SELECT
    transaction_id,
    sender_account,
    receiver_account,
    amount,
    transaction_type,
    status,
    reference_number,
    created_at
FROM Transactions
WHERE reference_number LIKE 'UUPMS-FRAUD-TEST-%'
   OR reference_number LIKE 'UUPMS-REPEAT-TEST-%'
ORDER BY created_at DESC;
SELECT
    flag_id,
    transaction_id,
    reason,
    severity,
    reviewed
FROM FraudFlags
ORDER BY flag_id;
SHOW CREATE PROCEDURE DetectFraud;