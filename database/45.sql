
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