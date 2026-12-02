USE uupms_db;

SELECT
    TABLE_NAME,
    GROUP_CONCAT(
        CONCAT(
            COLUMN_NAME,
            ' (', COLUMN_TYPE, ')',
            CASE
                WHEN COLUMN_KEY = 'PRI' THEN ' [PK]'
                WHEN COLUMN_KEY = 'UNI' THEN ' [UNIQUE]'
                WHEN COLUMN_KEY = 'MUL' THEN ' [INDEX]'
                ELSE ''
            END,
            CASE
                WHEN IS_NULLABLE = 'NO' THEN ' NOT NULL'
                ELSE ' NULL'
            END
        )
        ORDER BY ORDINAL_POSITION
        SEPARATOR ', '
    ) AS complete_schema
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'uupms_db'
GROUP BY TABLE_NAME
ORDER BY TABLE_NAME;