
USE uupms_db;

START TRANSACTION;

-- Check sender balance
SELECT balance
FROM BankAccounts
WHERE account_id = 1
FOR UPDATE;

-- Debit sender only if sufficient balance exists
UPDATE BankAccounts
SET balance = balance - 1000
WHERE account_id = 1
  AND status = 'ACTIVE'
  AND balance >= 1000;

-- Verify that exactly one sender row was updated.
-- If not, run ROLLBACK instead of continuing.

-- Credit receiver
UPDATE BankAccounts
SET balance = balance + 1000
WHERE account_id = 2
  AND status = 'ACTIVE';

-- Verify that exactly one receiver row was updated.
-- If not, run ROLLBACK instead of continuing.

-- Record the simulated transaction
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
    1,
    2,
    1000,
    'UPI',
    'SUCCESS',
    'UUPMS-DEMO-0001',
    'First simulated transfer'
);

COMMIT;
