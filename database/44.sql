SELECT
    f.flag_id,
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
    reference_number,
    created_at
FROM Transactions
WHERE sender_account = 4
ORDER BY created_at DESC;
USE uupms_db;

INSERT INTO Transactions (
    sender_account,
    receiver_account,
    amount,
    transaction_type,
    status,
    reference_number,
    remark
)
VALUES
(
    4, 1, 5.00, 'UPI', 'SUCCESS',
    'UUPMS-REPEAT-TEST-001',
    'TEST ONLY - repeated transfer rule'
),
(
    4, 1, 5.00, 'UPI', 'SUCCESS',
    'UUPMS-REPEAT-TEST-002',
    'TEST ONLY - repeated transfer rule'
);
CALL DetectFraud();
SELECT
    t.reference_number,
    t.amount,
    f.reason,
    f.severity
FROM FraudFlags AS f
JOIN Transactions AS t
    ON t.transaction_id = f.transaction_id
WHERE t.reference_number LIKE 'UUPMS-REPEAT-TEST-%';

USE uupms_db;

START TRANSACTION;

DELETE f
FROM FraudFlags AS f
JOIN Transactions AS t
    ON t.transaction_id = f.transaction_id
WHERE t.reference_number IN (
    'UUPMS-FRAUD-TEST-001',
    'UUPMS-REPEAT-TEST-001',
    'UUPMS-REPEAT-TEST-002'
);

DELETE FROM Transactions
WHERE reference_number IN (
    'UUPMS-FRAUD-TEST-001',
    'UUPMS-REPEAT-TEST-001',
    'UUPMS-REPEAT-TEST-002'
);

COMMIT;

SELECT COUNT(*) AS remaining_test_transactions
FROM Transactions
WHERE reference_number IN (
    'UUPMS-FRAUD-TEST-001',
    'UUPMS-REPEAT-TEST-001',
    'UUPMS-REPEAT-TEST-002'
);