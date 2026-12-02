USE uupms_db;

SELECT
    u.name,
    ba.account_id,
    ba.balance
FROM Users u
JOIN BankAccounts ba
    ON u.user_id = ba.user_id
ORDER BY ba.account_id;