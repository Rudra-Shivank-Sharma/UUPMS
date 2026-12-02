SELECT
    account_id,
    user_id,
    balance,
    status
FROM BankAccounts
WHERE account_id IN (1, 4);

SELECT
    COUNT(*) AS existing_flags
FROM FraudFlags;