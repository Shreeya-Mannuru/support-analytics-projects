-- Improvement v1.2: a busy log that goes quiet is a warning sign, and no severity filter can see it.
-- LAG gets the time of the previous line; the difference is the length of the silence.
WITH g AS (
    SELECT lag(ts) OVER (ORDER BY ts, line_id) AS quiet_from, ts AS quiet_until, level AS next_level, left(message, 90) AS next_message
    FROM logs.events WHERE system = 'Hadoop'
)
SELECT quiet_from, quiet_until, round(date_diff('millisecond', quiet_from, quiet_until) / 1000.0, 1) AS seconds_quiet, next_level, next_message
FROM g WHERE quiet_from IS NOT NULL ORDER BY seconds_quiet DESC LIMIT 5;
