
USE uupms_db;

INSERT INTO BankAccounts
(user_id, bank_id, account_number, balance, account_type)
VALUES
(1, 1, '100000000001', 25000.00, 'SAVINGS'),
(2, 2, '200000000002', 15000.00, 'SAVINGS'),
(3, 3, '300000000003', 10000.00, 'SAVINGS');

SELECT * FROM BankAccounts;

INSERT INTO UPI_IDs
(account_id, upi_address, is_default)
VALUES
(1, 'aarav@uupms', TRUE),
(2, 'priya@uupms', TRUE),
(3, 'rohan@uupms', TRUE);

SELECT * FROM UPI_IDs;

SELECT
    u.name AS user_name,
    b.bank_name,
    ba.account_number,
    ba.balance,
    up.upi_address
FROM Users u
JOIN BankAccounts ba
    ON u.user_id = ba.user_id
JOIN Banks b
    ON ba.bank_id = b.bank_id
JOIN UPI_IDs up
    ON ba.account_id = up.account_id;
