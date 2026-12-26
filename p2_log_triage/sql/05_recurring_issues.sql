-- Systemic weaknesses: how much of the noise comes from a few repeated messages? (Pareto)
WITH t AS (
    SELECT system, level, left(template, 110) AS pattern, count(*) AS times
    FROM logs.events WHERE level <> 'INFO' GROUP BY ALL
)
SELECT system, level, pattern, times,
       round(100.0 * sum(times) OVER (ORDER BY times DESC, system, pattern) / sum(times) OVER (), 1) AS cumulative_pct
FROM t ORDER BY times DESC, system, pattern LIMIT 12;
