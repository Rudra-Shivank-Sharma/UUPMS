
USE uupms_db;

DESCRIBE Users;

USE uupms_db;

ALTER TABLE Users
ADD COLUMN role ENUM('USER', 'ADMIN')
NOT NULL DEFAULT 'USER';

SELECT user_id, name, email, role
FROM Users
ORDER BY user_id;
UPDATE Users
SET role = 'ADMIN'
WHERE user_id = 6;
SELECT user_id, name, email, role
FROM Users
WHERE role = 'ADMIN';
SELECT user_id, name, email, role, account_status
FROM Users
WHERE user_id = 6;