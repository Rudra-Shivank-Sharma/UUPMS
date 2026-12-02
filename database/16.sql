USE uupms_db;

INSERT INTO QRCodes
    (upi_id, qr_type, qr_reference)
VALUES
    (1, 'STATIC', 'QR-DEMO-AARAV-001'),
    (2, 'STATIC', 'QR-DEMO-PRIYA-001'),
    (3, 'DYNAMIC', 'QR-DEMO-ROHAN-001');
    SELECT
    q.qr_code_id,
    u.name AS account_holder,
    upi.upi_address,
    q.qr_type,
    q.qr_reference,
    q.is_active
FROM QRCodes q
JOIN UPI_IDs upi
    ON q.upi_id = upi.upi_id
JOIN BankAccounts ba
    ON upi.account_id = ba.account_id
JOIN Users u
    ON ba.user_id = u.user_id;