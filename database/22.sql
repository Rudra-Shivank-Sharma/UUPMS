
USE uupms_db;

SELECT
    pr.request_id,
    requester.name AS requested_by,
    payer.name AS requested_from,
    pr.amount,
    pr.status,
    pr.expires_at
FROM PaymentRequests pr
JOIN Users requester
    ON pr.requester_user_id = requester.user_id
JOIN Users payer
    ON pr.payer_user_id = payer.user_id
ORDER BY pr.request_id DESC;
