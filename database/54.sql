SELECT
    account_id,
    balance
FROM BankAccounts
WHERE account_id = 4;

SELECT *
FROM AccountAudit
WHERE account_id = 4
ORDER BY changed_at DESC;
SELECT TABLE_NAME, ENGINE
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_SCHEMA = 'uupms_db'
AND TABLE_NAME IN ('BankAccounts', 'AccountAudit');