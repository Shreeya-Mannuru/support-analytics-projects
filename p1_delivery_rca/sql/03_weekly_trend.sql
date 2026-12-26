-- When did it start and stop? CTE + window functions: compare each week with the average of the 8 weeks before it.
WITH weekly AS (
    SELECT date_trunc('week', purchased_at)::DATE AS week_start,
           count(*) AS orders,
           100.0 * avg(is_late) AS late_pct,
           avg(transit_days) AS avg_transit_days
    FROM olist.deliveries
    WHERE purchased_at >= '2017-08-01' AND purchased_at < '2018-07-01'
    GROUP BY 1
), baseline AS (
    SELECT *, avg(late_pct) OVER (ORDER BY week_start ROWS BETWEEN 8 PRECEDING AND 1 PRECEDING) AS prior_8wk_late_pct
    FROM weekly
)
SELECT week_start, orders, round(late_pct, 1) AS late_pct,
       round(prior_8wk_late_pct, 1) AS prior_8wk_late_pct,
       round(avg_transit_days, 1) AS avg_transit_days,
       CASE WHEN late_pct > 1.5 * prior_8wk_late_pct THEN 'ALERT' ELSE '' END AS alert
FROM baseline ORDER BY week_start;
