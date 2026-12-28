USE CATALOG paimon_catalog;
USE demo4;
SET 'execution.runtime-mode' = 'batch';
SET 'table.dml-sync' = 'true';
SET 'sql-client.execution.result-mode' = 'tableau';
CREATE TABLE vortex_smoke (
    user_id BIGINT,
    event_day DATE,
    amount INT
) WITH (
    'file.format' = 'vortex',
    'bucket' = '2',
    'bucket-key' = 'user_id'
);
INSERT INTO vortex_smoke VALUES
    (1, DATE '2026-04-25', 10),
    (2, DATE '2026-04-26', 20),
    (3, DATE '2026-04-26', 30);
SELECT user_id, amount
FROM vortex_smoke
WHERE event_day = DATE '2026-04-26'
ORDER BY user_id;
