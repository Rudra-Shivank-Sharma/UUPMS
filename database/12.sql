USE uupms_db;

CREATE TABLE AccountAudit (
    audit_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    account_id INT NOT NULL,
    old_balance DECIMAL(12,2) NOT NULL,
    new_balance DECIMAL(12,2) NOT NULL,
    changed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    change_type VARCHAR(20) NOT NULL
);
DELIMITER $$

CREATE TRIGGER trg_account_balance_audit
AFTER UPDATE ON BankAccounts
FOR EACH ROW
BEGIN
    IF OLD.balance <> NEW.balance THEN
        INSERT INTO AccountAudit (
            account_id,
            old_balance,
            new_balance,
            change_type
        )
        VALUES (
            NEW.account_id,
            OLD.balance,
            NEW.balance,
            'BALANCE_UPDATE'
        );
    END IF;
END$$

DELIMITER ;
SHOW TRIGGERS FROM uupms_db;
START TRANSACTION;

UPDATE BankAccounts
SET balance = balance + 1.00
WHERE account_id = 1;

SELECT account_id, balance
FROM BankAccounts
WHERE account_id = 1;
UPDATE BankAccounts
SET balance = balance - 1.00
WHERE account_id = 1;

COMMIT;
SELECT *
FROM AccountAudit
ORDER BY audit_id DESC
LIMIT 5;