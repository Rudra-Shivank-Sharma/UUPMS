START TRANSACTION;

UPDATE BankAccounts
SET balance = balance + 1
WHERE account_id = 4;

SELECT *
FROM AccountAudit
WHERE account_id = 4
ORDER BY audit_id DESC
LIMIT 1;

ROLLBACK;