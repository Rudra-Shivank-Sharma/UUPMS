USE uupms_db;

SELECT * FROM Beneficiaries;
SELECT upi_id, account_id, upi_address FROM UPI_IDs;
SELECT user_id, name FROM Users;
INSERT INTO Beneficiaries
    (user_id, beneficiary_upi_id, nickname)
VALUES
    (1, 2, 'Priya'),
    (2, 1, 'Aarav');
SELECT
    u.name AS user_name,
    b.nickname AS saved_contact,
    saved_user.name AS beneficiary_name,
    upi.upi_address
FROM Beneficiaries b
JOIN Users u
    ON b.user_id = u.user_id
JOIN UPI_IDs upi
    ON b.beneficiary_upi_id = upi.upi_id
JOIN BankAccounts ba
    ON upi.account_id = ba.account_id
JOIN Users saved_user
    ON ba.user_id = saved_user.user_id;