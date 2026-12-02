USE uupms_db;

SELECT
    flag_id,
    transaction_id,
    reason,
    severity,
    reviewed,
    created_at
FROM FraudFlags
ORDER BY created_at DESC;

USE uupms_db;

SHOW CREATE PROCEDURE DetectFraud;

USE uupms_db;

SHOW CREATE TABLE Transactions;

USE uupms_db;

START TRANSACTION;

INSERT INTO Transactions (
    sender_account,
    receiver_account,
    amount,
    transaction_type,
    status,
    reference_number,
    remark
)
VALUES (
    4,
    1,
    12000.00,
    'UPI',
    'SUCCESS',
    'UUPMS-FRAUD-TEST-001',
    'TEST ONLY - large transaction fraud rule'
);

COMMIT;

CALL DetectFraud();

SELECT
    f.flag_id,
    f.transaction_id,
    t.reference_number,
    t.amount,
    f.reason,
    f.severity,
    f.reviewed
FROM FraudFlags AS f
JOIN Transactions AS t
    ON t.transaction_id = f.transaction_id
WHERE t.reference_number = 'UUPMS-FRAUD-TEST-001';
USE uupms_db;

SELECT
    transaction_id,
    sender_account,
    receiver_account,
    amount,
    status,
    reference_number
FROM Transactions
WHERE reference_number = 'UUPMS-FRAUD-TEST-001';
SELECT account_id, status
FROM BankAccounts
WHERE account_id IN (1, 4);
INSERT INTO Transactions (
    sender_account,
    receiver_account,
    amount,
    transaction_type,
    status,
    reference_number,
    remark
)
VALUES (
    4,
    1,
    12000.00,
    'UPI',
    'SUCCESS',
    'UUPMS-FRAUD-TEST-001',
    'TEST ONLY - large transaction fraud rule'
);

USE uupms_db;

SELECT
    transaction_id,
    sender_account,
    receiver_account,
    amount,
    status,
    reference_number,
    remark
FROM Transactions
WHERE reference_number = 'UUPMS-FRAUD-TEST-001';
