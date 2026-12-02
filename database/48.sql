START TRANSACTION;

INSERT INTO Transactions
    (sender_account, receiver_account, amount,
     transaction_type, status, reference_number, remark)
VALUES
    (4, 1, 12000.00, 'UPI', 'SUCCESS',
     'UUPMS-FRAUD-TEST-001', 'Fraud detection test'),

    (4, 1, 5.00, 'UPI', 'SUCCESS',
     'UUPMS-REPEAT-TEST-001', 'Repeated transfer test'),

    (4, 1, 5.00, 'UPI', 'SUCCESS',
     'UUPMS-REPEAT-TEST-002', 'Repeated transfer test'),

    (4, 1, 5.00, 'UPI', 'SUCCESS',
     'UUPMS-REPEAT-TEST-003', 'Repeated transfer test');

COMMIT;
SELECT
    transaction_id,
    sender_account,
    receiver_account,
    amount,
    status,
    reference_number,
    created_at
FROM Transactions
WHERE reference_number LIKE 'UUPMS-FRAUD-TEST-%'
   OR reference_number LIKE 'UUPMS-REPEAT-TEST-%'
ORDER BY created_at;