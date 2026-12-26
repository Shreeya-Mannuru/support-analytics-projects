-- What if the promise had NOT been shortened? Give each incident order back the days its state lost.
WITH promise AS (
    SELECT state, avg(promised_days) FILTER (period = '1 before') - avg(promised_days) FILTER (period = '2 incident') AS days_cut
    FROM olist.deliveries GROUP BY state
)
SELECT count(*) AS incident_orders, sum(is_late)::BIGINT AS actual_late,
       round(100.0 * avg(is_late), 1) AS actual_late_pct,
       sum((days_vs_promise > coalesce(days_cut, 0))::INT)::BIGINT AS late_with_old_promise,
       round(100.0 * avg((days_vs_promise > coalesce(days_cut, 0))::INT), 1) AS late_pct_with_old_promise
FROM olist.deliveries JOIN promise USING (state)
WHERE period = '2 incident';
