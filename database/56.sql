SELECT account_id, balance
FROM BankAccounts
WHERE account_id = 4;

SELECT *
FROM AccountAudit
WHERE account_id = 4
ORDER BY audit_id DESC
LIMIT 1;