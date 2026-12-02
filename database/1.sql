
USE uupms_db;

-- 1. UPI IDs
CREATE TABLE UPI_IDs (
    upi_id INT AUTO_INCREMENT PRIMARY KEY,
    account_id INT NOT NULL,
    upi_address VARCHAR(100) NOT NULL UNIQUE,
    is_default BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_upi_account
        FOREIGN KEY (account_id)
        REFERENCES BankAccounts(account_id)
);

-- 2. Registered devices
CREATE TABLE Devices (
    device_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    device_name VARCHAR(100) NOT NULL,
    device_identifier VARCHAR(150) UNIQUE,
    last_login DATETIME,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_device_user
        FOREIGN KEY (user_id)
        REFERENCES Users(user_id)
);

-- 3. Saved beneficiaries
CREATE TABLE Beneficiaries (
    beneficiary_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    beneficiary_upi_id INT NOT NULL,
    nickname VARCHAR(100),
    is_favourite BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT uq_saved_beneficiary
        UNIQUE (user_id, beneficiary_upi_id),

    CONSTRAINT fk_beneficiary_user
        FOREIGN KEY (user_id)
        REFERENCES Users(user_id),

    CONSTRAINT fk_beneficiary_upi
        FOREIGN KEY (beneficiary_upi_id)
        REFERENCES UPI_IDs(upi_id)
);

-- 4. User daily spending limit configuration
CREATE TABLE DailyLimits (
    limit_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL UNIQUE,
    daily_limit DECIMAL(12,2) NOT NULL DEFAULT 100000.00,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT chk_daily_limit
        CHECK (daily_limit > 0),

    CONSTRAINT fk_limit_user
        FOREIGN KEY (user_id)
        REFERENCES Users(user_id)
);

-- 5. Daily spending records
-- Separate table so spending is tracked by date.
CREATE TABLE DailyLimitUsage (
    user_id INT NOT NULL,
    usage_date DATE NOT NULL,
    amount_spent DECIMAL(12,2) NOT NULL DEFAULT 0.00,

    PRIMARY KEY (user_id, usage_date),

    CONSTRAINT chk_amount_spent
        CHECK (amount_spent >= 0),

    CONSTRAINT fk_usage_user
        FOREIGN KEY (user_id)
        REFERENCES Users(user_id)
);

SHOW TABLES;

USE uupms_db;

-- 1. Transactions
CREATE TABLE Transactions (
    transaction_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    sender_account INT NOT NULL,
    receiver_account INT NOT NULL,
    amount DECIMAL(12,2) NOT NULL,
    transaction_type ENUM('UPI', 'QR', 'SELF_TRANSFER')
        NOT NULL DEFAULT 'UPI',
    status ENUM('PENDING', 'SUCCESS', 'FAILED', 'REJECTED')
        NOT NULL DEFAULT 'PENDING',
    reference_number VARCHAR(40) NOT NULL UNIQUE,
    remark VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT chk_transaction_amount
        CHECK (amount > 0),

    CONSTRAINT chk_different_accounts
        CHECK (sender_account <> receiver_account),

    CONSTRAINT fk_transaction_sender
        FOREIGN KEY (sender_account)
        REFERENCES BankAccounts(account_id),

    CONSTRAINT fk_transaction_receiver
        FOREIGN KEY (receiver_account)
        REFERENCES BankAccounts(account_id)
);

-- 2. QR Codes
CREATE TABLE QRCodes (
    qr_code_id INT AUTO_INCREMENT PRIMARY KEY,
    upi_id INT NOT NULL,
    qr_type ENUM('STATIC', 'DYNAMIC', 'MERCHANT')
        NOT NULL DEFAULT 'STATIC',
    qr_reference VARCHAR(100) NOT NULL UNIQUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,

    CONSTRAINT fk_qr_upi
        FOREIGN KEY (upi_id)
        REFERENCES UPI_IDs(upi_id)
);

-- 3. Payment Requests
CREATE TABLE PaymentRequests (
    request_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    requester_user_id INT NOT NULL,
    payer_user_id INT NOT NULL,
    amount DECIMAL(12,2) NOT NULL,
    status ENUM('PENDING', 'ACCEPTED', 'REJECTED', 'EXPIRED')
        NOT NULL DEFAULT 'PENDING',
    expires_at DATETIME NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT chk_request_amount
        CHECK (amount > 0),

    CONSTRAINT chk_different_users
        CHECK (requester_user_id <> payer_user_id),

    CONSTRAINT fk_request_requester
        FOREIGN KEY (requester_user_id)
        REFERENCES Users(user_id),

    CONSTRAINT fk_request_payer
        FOREIGN KEY (payer_user_id)
        REFERENCES Users(user_id)
);

-- 4. Fraud Flags
CREATE TABLE FraudFlags (
    flag_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    transaction_id BIGINT NOT NULL,
    reason VARCHAR(255) NOT NULL,
    severity ENUM('LOW', 'MEDIUM', 'HIGH')
        NOT NULL DEFAULT 'LOW',
    reviewed BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_fraud_transaction
        FOREIGN KEY (transaction_id)
        REFERENCES Transactions(transaction_id)
);

-- Verify all tables
SHOW TABLES;
