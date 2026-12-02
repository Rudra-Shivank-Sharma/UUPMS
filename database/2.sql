USE uupms_db;
SHOW TABLES;

USE uupms_db;

CREATE TABLE Transactions (
    transaction_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    sender_account INT NOT NULL,
    receiver_account INT NOT NULL,
    amount DECIMAL(12,2) NOT NULL,
    transaction_type ENUM('UPI','QR','SELF_TRANSFER')
        NOT NULL DEFAULT 'UPI',
    status ENUM('PENDING','SUCCESS','FAILED','REJECTED')
        NOT NULL DEFAULT 'PENDING',
    reference_number VARCHAR(40) NOT NULL UNIQUE,
    remark VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CHECK (amount > 0),
    CHECK (sender_account <> receiver_account),
    FOREIGN KEY (sender_account)
        REFERENCES BankAccounts(account_id),
    FOREIGN KEY (receiver_account)
        REFERENCES BankAccounts(account_id)
);

CREATE TABLE QRCodes (
    qr_code_id INT AUTO_INCREMENT PRIMARY KEY,
    upi_id INT NOT NULL,
    qr_type ENUM('STATIC','DYNAMIC','MERCHANT')
        NOT NULL DEFAULT 'STATIC',
    qr_reference VARCHAR(100) NOT NULL UNIQUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    FOREIGN KEY (upi_id) REFERENCES UPI_IDs(upi_id)
);

CREATE TABLE PaymentRequests (
    request_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    requester_user_id INT NOT NULL,
    payer_user_id INT NOT NULL,
    amount DECIMAL(12,2) NOT NULL,
    status ENUM('PENDING','ACCEPTED','REJECTED','EXPIRED')
        NOT NULL DEFAULT 'PENDING',
    expires_at DATETIME NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CHECK (amount > 0),
    CHECK (requester_user_id <> payer_user_id),
    FOREIGN KEY (requester_user_id)
        REFERENCES Users(user_id),
    FOREIGN KEY (payer_user_id)
        REFERENCES Users(user_id)
);

CREATE TABLE FraudFlags (
    flag_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    transaction_id BIGINT NOT NULL,
    reason VARCHAR(255) NOT NULL,
    severity ENUM('LOW','MEDIUM','HIGH') NOT NULL DEFAULT 'LOW',
    reviewed BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (transaction_id)
        REFERENCES Transactions(transaction_id)
);

SHOW TABLES;
