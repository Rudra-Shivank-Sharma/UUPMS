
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
    DECLARE v_request_status VARCHAR(20);
    DECLARE v_expiry DATETIME;

    DECLARE v_sender_account INT;
    DECLARE v_receiver_account INT;
    DECLARE v_sender_balance DECIMAL(12,2);
    DECLARE v_sender_status VARCHAR(20);
    DECLARE v_receiver_status VARCHAR(20);

    DECLARE v_daily_limit DECIMAL(12,2);
    DECLARE v_spent DECIMAL(12,2) DEFAULT 0;
    DECLARE v_not_found BOOLEAN DEFAULT FALSE;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_not_found = TRUE;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF p_reference IS NULL OR TRIM(p_reference) = '' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Reference is required';
    END IF;

    START TRANSACTION;

    -- Lock the request to prevent duplicate acceptance
    SET v_not_found = FALSE;

    SELECT requester_user_id, payer_user_id,
           amount, status, expires_at
    INTO v_requester_id, v_payer_id,
         v_amount, v_request_status, v_expiry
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

    IF v_request_status <> 'PENDING' THEN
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

    IF v_requester_id = v_payer_id OR v_amount <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Invalid payment request';
    END IF;

    -- Find and lock the payer's active account
    SET v_not_found = FALSE;

    SELECT account_id, balance, status
    INTO v_sender_account, v_sender_balance, v_sender_status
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

    -- Find and lock the requester's active account
    SET v_not_found = FALSE;

    SELECT account_id, status
    INTO v_receiver_account, v_receiver_status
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

    IF v_sender_status <> 'ACTIVE'
       OR v_receiver_status <> 'ACTIVE' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Both accounts must be active';
    END IF;

    IF v_sender_balance < v_amount THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Insufficient balance';
    END IF;

    -- Retrieve the payer's daily limit
    SET v_not_found = FALSE;

    SELECT daily_limit
    INTO v_daily_limit
    FROM DailyLimits
    WHERE user_id = v_payer_id;

    IF v_not_found THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Daily limit not configured';
    END IF;

    -- Create today's usage record if necessary
    INSERT INTO DailyLimitUsage
        (user_id, usage_date, amount_spent)
    VALUES
        (v_payer_id, CURDATE(), 0)
    ON DUPLICATE KEY UPDATE
        amount_spent = amount_spent;

    -- Lock today's usage
    SELECT amount_spent
    INTO v_spent
    FROM DailyLimitUsage
    WHERE user_id = v_payer_id
      AND usage_date = CURDATE()
    FOR UPDATE;

    IF v_spent + v_amount > v_daily_limit THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Daily transaction limit exceeded';
    END IF;

    -- Debit payer and credit requester
    UPDATE BankAccounts
    SET balance = balance - v_amount
    WHERE account_id = v_sender_account;

    UPDATE BankAccounts
    SET balance = balance + v_amount
    WHERE account_id = v_receiver_account;

    -- Update daily spending
    UPDATE DailyLimitUsage
    SET amount_spent = amount_spent + v_amount
    WHERE user_id = v_payer_id
      AND usage_date = CURDATE();

    -- Record the successful payment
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
        v_sender_account,
        v_receiver_account,
        v_amount,
        'UPI',
        'SUCCESS',
        p_reference,
        CONCAT('Payment request #', p_request_id)
    );

    -- Accept the request in the SAME transaction
    UPDATE PaymentRequests
    SET status = 'ACCEPTED'
    WHERE request_id = p_request_id
      AND status = 'PENDING';

    IF ROW_COUNT() <> 1 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Request status update failed';
    END IF;

    COMMIT;
END$$

DELIMITER ;
SHOW CREATE PROCEDURE AcceptPaymentRequest;