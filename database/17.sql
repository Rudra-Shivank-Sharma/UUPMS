USE uupms_db;

INSERT INTO PaymentRequests
    (requester_user_id, payer_user_id, amount, status, expires_at)
VALUES
    (2, 1, 500.00, 'PENDING', DATE_ADD(NOW(), INTERVAL 1 DAY));
    SELECT
    pr.request_id,
    requester.name AS requested_by,
    payer.name AS requested_from,
    pr.amount,
    pr.status,
    pr.created_at,
    pr.expires_at
FROM PaymentRequests pr
JOIN Users requester
    ON pr.requester_user_id = requester.user_id
JOIN Users payer
    ON pr.payer_user_id = payer.user_id
ORDER BY pr.request_id DESC;