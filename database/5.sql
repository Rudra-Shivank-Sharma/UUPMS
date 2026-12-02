USE uupms_db;

SELECT
    account_id,
    account_number,
    balance
FROM BankAccounts
ORDER BY account_id;