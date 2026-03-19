-- Решение заданий по ClickHouse

-- 1. Создание таблицы
-- TODO: скопируйте и доработайте CREATE TABLE из schema.sql
CREATE DATABASE IF NOT EXISTS homework;

CREATE TABLE IF NOT EXISTS homework.server_logs
(
    timestamp DateTime,
    user_id UInt32,
    endpoint String,
    response_time_ms UInt32,
    status_code UInt16
) ENGINE = MergeTree()
PRIMARY KEY (timestamp)
ORDER BY (timestamp, endpoint); -- TODO: выберите подходящий порядок сортировки

-- 2. Загрузка данных из CSV
-- Подсказка: можно использовать clickhouse-client с параметром --query
-- Пример команды (выполняется в терминале):
-- cat server_logs.csv | clickhouse-client --query="INSERT INTO server_logs FORMAT CSVWithNames"


-- 3. Запрос: Топ-5 самых медленных endpoint'ов (по среднему времени ответа)
-- TODO: напишите SELECT запрос
SELECT endpoint, AVG(response_time_ms) as avg_respones_time_ms
FROM  homework.server_logs
GROUP BY endpoint
ORDER BY avg_respones_time_ms DESC
LIMIT 5;

-- 4. Запрос: Количество запросов по часам за весь период в логах
-- TODO: напишите SELECT запрос с использованием функции toHour() или formatDateTime()
SELECT date_and_hour, COUNT(*)
FROM homework.server_logs
GROUP BY formatDateTime(timestamp, '%Y-%m-%d %H') as date_and_hour
ORDER BY date_and_hour DESC;

-- 5. Запрос: Процент ошибок (status_code >= 400) для каждого endpoint'а
-- TODO: напишите SELECT запрос с вычислением процента ошибок

SELECT
endpoint,
errors / total * 100 as percent
FROM (
    SELECT
    endpoint,
    COUNTIf(status_code >= 400) AS errors,
    COUNT(*) AS total
    FROM homework.server_logs
    GROUP BY endpoint
);