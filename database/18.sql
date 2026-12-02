USE uupms_db;

INSERT INTO DailyLimits (user_id, daily_limit)
VALUES
    (1, 5000.00),
    (2, 5000.00)
ON DUPLICATE KEY UPDATE
    daily_limit = VALUES(daily_limit);
    SELECT
    u.name,
    dl.daily_limit,
    COALESCE(dlu.amount_spent, 0) AS amount_spent_today,
    dl.daily_limit -
        COALESCE(dlu.amount_spent, 0) AS remaining_limit
FROM Users u
JOIN DailyLimits dl
    ON u.user_id = dl.user_id
LEFT JOIN DailyLimitUsage dlu
    ON u.user_id = dlu.user_id
    AND dlu.usage_date = CURDATE()
WHERE u.user_id IN (1, 2);