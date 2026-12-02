
USE uupms_db;

-- Remove the old version before creating the updated one
DROP PROCEDURE IF EXISTS SendMoney;

DELIMITER $$

CREATE PROCEDURE SendMoney(
    IN p_sender_account INT,
    IN p_receiver_account INT,
    IN p_amount DECIMAL(12,2),
    IN p_reference VARCHAR(40),
    IN p_remark VARCHAR(255)
)
BEGIN
    DECLARE v_sender_balance DECIMAL(12,2);
    DECLARE v_sender_user INT;
    DECLARE v_sender_status VARCHAR(20);
    DECLARE v_receiver_status VARCHAR(20);
    DECLARE v_daily_limit DECIMAL(12,2);
    DECLARE v_spent DECIMAL(12,2) DEFAULT 0;
    DECLARE v_not_found BOOLEAN DEFAULT FALSE;

    -- Detect SELECT ... INTO returning no rows
    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_not_found = TRUE;

    -- Roll back any SQL exception
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    -- Validate input
    IF p_amount IS NULL OR p_amount <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Amount must be positive';
    END IF;

    IF p_sender_account = p_receiver_account THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Accounts must be different';
    END IF;

    IF p_reference IS NULL OR TRIM(p_reference) = '' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Reference is required';
    END IF;

    START TRANSACTION;

    -- Lock and validate sender account
    SET v_not_found = FALSE;

    SELECT user_id, balance, status
    INTO v_sender_user, v_sender_balance, v_sender_status
    FROM BankAccounts
    WHERE account_id = p_sender_account
    FOR UPDATE;

    IF v_not_found THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Sender account not found';
    END IF;

    -- Lock and validate receiver account
    SET v_not_found = FALSE;

    SELECT status
    INTO v_receiver_status
    FROM BankAccounts
    WHERE account_id = p_receiver_account
    FOR UPDATE;

    IF v_not_found THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Receiver account not found';
    END IF;

    IF v_sender_status <> 'ACTIVE'
       OR v_receiver_status <> 'ACTIVE' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Both accounts must be active';
    END IF;

    -- Check available balance
    IF v_sender_balance < p_amount THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Insufficient balance';
    END IF;

    -- Retrieve configured daily limit
    SET v_not_found = FALSE;

    SELECT daily_limit
    INTO v_daily_limit
    FROM DailyLimits
    WHERE user_id = v_sender_user;

    IF v_not_found THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Daily limit not configured';
    END IF;

    -- Ensure today's usage record exists
    INSERT INTO DailyLimitUsage (
        user_id,
        usage_date,
        amount_spent
    )
    VALUES (
        v_sender_user,
        CURDATE(),
        0
    )
    ON DUPLICATE KEY UPDATE
        usage_date = CURDATE();

    -- Lock the usage record to serialize spending updates
    SELECT amount_spent
    INTO v_spent
    FROM DailyLimitUsage
    WHERE user_id = v_sender_user
      AND usage_date = CURDATE()
    FOR UPDATE;

    -- Enforce daily limit
    IF v_spent + p_amount > v_daily_limit THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Daily transaction limit exceeded';
    END IF;

    -- Debit sender
    UPDATE BankAccounts
    SET balance = balance - p_amount
    WHERE account_id = p_sender_account;

    -- Credit receiver
    UPDATE BankAccounts
    SET balance = balance + p_amount
    WHERE account_id = p_receiver_account;

    -- Update daily spending
    UPDATE DailyLimitUsage
    SET amount_spent = amount_spent + p_amount
    WHERE user_id = v_sender_user
      AND usage_date = CURDATE();

    -- Record successful transaction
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
        p_sender_account,
        p_receiver_account,
        p_amount,
        'UPI',
        'SUCCESS',
        p_reference,
        p_remark
    );

    -- Save all changes together
    COMMIT;
END$$

DELIMITER ;
SHOW CREATE PROCEDURE SendMoney;
CALL SendMoney(
    1,
    2,
    4000.00,
    'UUPMS-LIMIT-TEST-001',
    'Daily limit test'
);