
USE uupms_db;

CREATE OR REPLACE VIEW TransactionHistory AS
SELECT
    t.transaction_id,
    t.reference_number,
    sender_user.name AS sender_name,
    receiver_user.name AS receiver_name,
    t.amount,
    t.transaction_type,
    t.status,
    t.remark,
    t.created_at
FROM Transactions t
JOIN BankAccounts sender_account
    ON t.sender_account = sender_account.account_id
JOIN Users sender_user
    ON sender_account.user_id = sender_user.user_id
JOIN BankAccounts receiver_account
    ON t.receiver_account = receiver_account.account_id
JOIN Users receiver_user
    ON receiver_account.user_id = receiver_user.user_id;
SELECT * 
FROM TransactionHistory;