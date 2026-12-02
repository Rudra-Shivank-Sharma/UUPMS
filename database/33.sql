
USE uupms_db;

DESCRIBE Transactions;

SELECT
    transaction_id,
    sender_account,
    amount,
    status,
    created_at
FROM Transactions
ORDER BY created_at DESC
LIMIT 10;
