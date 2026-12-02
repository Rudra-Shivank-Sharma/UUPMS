
USE uupms_db;

-- Insert sample banks
INSERT INTO Banks (bank_name, branch_name, ifsc)
VALUES
('State Bank of India', 'Pune Main Branch', 'SBIN0001234'),
('HDFC Bank', 'Pune Central Branch', 'HDFC0001234'),
('ICICI Bank', 'Pune City Branch', 'ICIC0001234');

-- Insert sample users
-- These are fictional demonstration accounts.
INSERT INTO Users
(name, email, phone, password_hash, kyc_status)
VALUES
('Aarav Sharma', 'aarav@example.com', '9000000001',
 'DEMO_HASH_1', 'VERIFIED'),
('Priya Patil', 'priya@example.com', '9000000002',
 'DEMO_HASH_2', 'VERIFIED'),
('Rohan Deshmukh', 'rohan@example.com', '9000000003',
 'DEMO_HASH_3', 'PENDING');

-- Verify inserted data
SELECT * FROM Banks;
SELECT user_id, name, email, phone, kyc_status FROM Users;
