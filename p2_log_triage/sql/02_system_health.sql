-- Which system needs attention first?
SELECT system, count(*) AS log_lines,
       count(*) FILTER (level = 'WARN') AS warn, count(*) FILTER (level = 'ERROR') AS error, count(*) FILTER (level = 'FATAL') AS fatal,
       round(100.0 * count(*) FILTER (level <> 'INFO') / count(*), 1) AS problem_pct,
       min(ts) AS first_line, max(ts) AS last_line
FROM logs.events GROUP BY system ORDER BY fatal DESC, error DESC, warn DESC;
