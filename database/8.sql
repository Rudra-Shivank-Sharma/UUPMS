
USE uupms_db;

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
    DECLARE v_sender_status VARCHAR(20);
    DECLARE v_receiver_status VARCHAR(20);
    DECLARE v_not_found BOOLEAN DEFAULT FALSE;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_not_found = TRUE;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF p_amount IS NULL OR p_amount <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Amount must be greater than zero';
    END IF;

    IF p_sender_account = p_receiver_account THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Sender and receiver must differ';
    END IF;

    IF p_reference IS NULL OR TRIM(p_reference) = '' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Reference number is required';
    END IF;

    START TRANSACTION;

    SET v_not_found = FALSE;

    SELECT balance, status
    INTO v_sender_balance, v_sender_status
    FROM BankAccounts
    WHERE account_id = p_sender_account
    FOR UPDATE;

    IF v_not_found THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Sender account not found';
    END IF;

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

    IF v_sender_balance < p_amount THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Insufficient balance';
    END IF;

    UPDATE BankAccounts
    SET balance = balance - p_amount
    WHERE account_id = p_sender_account;

    UPDATE BankAccounts
    SET balance = balance + p_amount
    WHERE account_id = p_receiver_account;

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

    COMMIT;
END$$

DELIMITER ;
