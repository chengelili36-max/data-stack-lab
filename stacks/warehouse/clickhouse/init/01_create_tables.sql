-- ClickHouse Streaming Pipeline: Kafka → MergeTree
-- This file runs automatically on first ClickHouse startup

-- 1. Target MergeTree table (persistent storage)
CREATE TABLE IF NOT EXISTS clickstream_events (
    event_date Date,
    event_time DateTime,
    user_id String,
    session_id String,
    page_url String,
    action String,
    device_type String,
    country String,
    referrer String
) ENGINE = MergeTree
PARTITION BY event_date
ORDER BY (event_date, event_time, user_id);

-- 2. Kafka Engine table (stream source)
-- Note: This table reads from Kafka but does NOT store data
CREATE TABLE IF NOT EXISTS clickstream_queue (
    user_id String,
    session_id String,
    page_url String,
    action String,
    timestamp Int64,
    device_type String,
    country String,
    referrer String
) ENGINE = Kafka
SETTINGS
    kafka_broker_list = 'ds-kafka:9092',
    kafka_topic_list = 'clickstream-events',
    kafka_group_name = 'clickhouse-consumer',
    kafka_format = 'JSONEachRow',
    kafka_num_consumers = 1,
    kafka_skip_broken_messages = 100;

-- 3. Materialized View (auto-pipes Kafka → MergeTree)
CREATE MATERIALIZED VIEW IF NOT EXISTS clickstream_events_mv TO clickstream_events AS
SELECT
    toDate(fromUnixTimestamp64Milli(timestamp)) AS event_date,
    toDateTime(fromUnixTimestamp64Milli(timestamp)) AS event_time,
    user_id,
    session_id,
    page_url,
    action,
    device_type,
    country,
    referrer
FROM clickstream_queue;

-- 4. Hourly aggregation view (for dashboards)
CREATE OR REPLACE VIEW clickstream_hourly AS
SELECT
    toStartOfHour(event_time) AS hour,
    action,
    device_type,
    country,
    count() AS event_count,
    uniq(user_id) AS unique_users,
    uniq(session_id) AS unique_sessions
FROM clickstream_events
GROUP BY hour, action, device_type, country
ORDER BY hour DESC;
