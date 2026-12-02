USE uupms_db;

SELECT user_id, name, email, kyc_status, account_status
FROM Users
ORDER BY user_id DESC;
SELECT
    user_id,
    account_id,
    bank_id,
    account_number,
    balance,
    account_type,
    status
FROM BankAccounts
ORDER BY user_id, account_id;
SELECT user_id, name, email
FROM Users
ORDER BY user_id;
DESCRIBE BankAccounts;
SELECT bank_id, bank_name
FROM Banks;
USE uupms_db;

INSERT INTO BankAccounts (
    user_id,
    bank_id,
    account_number,
    balance,
    account_type,
    status
)
VALUES (
    5,
    1,
    '500000000005',
    0.00,
    'SAVINGS',
    'ACTIVE'
);
SELECT
    user_id,
    account_id,
    bank_id,
    account_number,
    balance,
    account_type,
    status
FROM BankAccounts
WHERE user_id = 5;