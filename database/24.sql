
USE uupms_db;

INSERT INTO PaymentRequests
    (requester_user_id, payer_user_id, amount, status, expires_at)
VALUES
    (2, 1, 500.00, 'PENDING', DATE_ADD(NOW(), INTERVAL 1 DAY));

SELECT
    request_id,
    requester_user_id,
    payer_user_id,
    amount,
    status,
    expires_at
FROM PaymentRequests
ORDER BY request_id DESC
LIMIT 1;
