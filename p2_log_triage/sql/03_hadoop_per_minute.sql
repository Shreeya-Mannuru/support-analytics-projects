-- When did Hadoop go from healthy to failing? LAG shows the change from the minute before.
WITH m AS (
    SELECT date_trunc('minute', ts) AS minute, count(*) AS log_lines,
           count(*) FILTER (level <> 'INFO') AS problems
    FROM logs.events WHERE system = 'Hadoop' GROUP BY 1
)
SELECT minute, log_lines, problems, round(100.0 * problems / log_lines, 1) AS problem_pct,
       problems - lag(problems) OVER (ORDER BY minute) AS change_vs_prev_minute
FROM m ORDER BY minute;
