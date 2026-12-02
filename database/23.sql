
USE uupms_db;

DROP PROCEDURE IF EXISTS RejectPaymentRequest;

DELIMITER $$

CREATE PROCEDURE RejectPaymentRequest(
    IN p_request_id BIGINT,
    IN p_payer_user_id INT
)
BEGIN
    DECLARE v_payer_id INT;
    DECLARE v_status VARCHAR(20);
    DECLARE v_expiry DATETIME;
    DECLARE v_not_found BOOLEAN DEFAULT FALSE;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_not_found = TRUE;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SET v_not_found = FALSE;

    SELECT payer_user_id, status, expires_at
    INTO v_payer_id, v_status, v_expiry
    FROM PaymentRequests
    WHERE request_id = p_request_id
    FOR UPDATE;

    IF v_not_found THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Payment request not found';
    END IF;

    IF v_payer_id <> p_payer_user_id THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Not authorized to reject this request';
    END IF;

    IF v_status <> 'PENDING' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Request is not pending';
    END IF;

    IF v_expiry <= NOW() THEN
        UPDATE PaymentRequests
        SET status = 'EXPIRED'
        WHERE request_id = p_request_id;

        COMMIT;

        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Request expired';
    END IF;

    UPDATE PaymentRequests
    SET status = 'REJECTED'
    WHERE request_id = p_request_id;

    COMMIT;
END$$

DELIMITER ;
CALL RejectPaymentRequest(1, 1);
SELECT
    request_id,
    requester_user_id,
    payer_user_id,
    amount,
    status
FROM PaymentRequests
WHERE request_id = 1;

USE uupms_db;

INSERT INTO PaymentRequests
    (requester_user_id, payer_user_id, amount, status, expires_at)
VALUES
    (2, 1, 500.00, 'PENDING', DATE_ADD(NOW(), INTERVAL 1 DAY));

SELECT request_id, requester_user_id, payer_user_id,
       amount, status, expires_at
FROM PaymentRequests
ORDER BY request_id DESC
LIMIT 1;
