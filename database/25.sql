
USE uupms_db;

DROP PROCEDURE IF EXISTS AcceptPaymentRequest;

DELIMITER $$

CREATE PROCEDURE AcceptPaymentRequest(
    IN p_request_id BIGINT,
    IN p_payer_user_id INT,
    IN p_reference VARCHAR(40)
)
BEGIN
    DECLARE v_requester_id INT;
    DECLARE v_payer_id INT;
    DECLARE v_amount DECIMAL(12,2);
    DECLARE v_status VARCHAR(20);
    DECLARE v_expiry DATETIME;
    DECLARE v_sender_account INT;
    DECLARE v_receiver_account INT;
    DECLARE v_not_found BOOLEAN DEFAULT FALSE;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_not_found = TRUE;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT requester_user_id, payer_user_id, amount,
           status, expires_at
    INTO v_requester_id, v_payer_id, v_amount,
         v_status, v_expiry
    FROM PaymentRequests
    WHERE request_id = p_request_id
    FOR UPDATE;

    IF v_not_found THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Payment request not found';
    END IF;

    IF v_payer_id <> p_payer_user_id THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Not authorized to accept request';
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
            SET MESSAGE_TEXT = 'Payment request expired';
    END IF;

    SET v_not_found = FALSE;

    SELECT account_id
    INTO v_sender_account
    FROM BankAccounts
    WHERE user_id = v_payer_id
      AND status = 'ACTIVE'
    ORDER BY account_id
    LIMIT 1
    FOR UPDATE;

    IF v_not_found THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No active payer account';
    END IF;

    SET v_not_found = FALSE;

    SELECT account_id
    INTO v_receiver_account
    FROM BankAccounts
    WHERE user_id = v_requester_id
      AND status = 'ACTIVE'
    ORDER BY account_id
    LIMIT 1
    FOR UPDATE;

    IF v_not_found THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No active requester account';
    END IF;

    -- SendMoney owns the transfer transaction.
    -- Do not wrap it in a separate transaction here.
    COMMIT;

    CALL SendMoney(
        v_sender_account,
        v_receiver_account,
        v_amount,
        p_reference,
        CONCAT('Payment request #', p_request_id)
    );

    -- Mark accepted only after SendMoney succeeds.
    UPDATE PaymentRequests
    SET status = 'ACCEPTED'
    WHERE request_id = p_request_id
      AND status = 'PENDING';

    IF ROW_COUNT() <> 1 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Could not update request status';
    END IF;
END$$

DELIMITER ;
SHOW CREATE PROCEDURE AcceptPaymentRequest;