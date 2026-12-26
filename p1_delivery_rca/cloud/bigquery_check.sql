-- Google BigQuery version of 04_which_leg.sql. Load output/deliveries.parquet as table support.deliveries first.
-- Expected for '2 incident': 13558 orders, 2254 late, 16.6%.
SELECT period, COUNT(*) AS orders, SUM(is_late) AS late_orders,
       ROUND(100 * AVG(is_late), 1) AS late_pct,
       ROUND(AVG(transit_days), 2) AS transit_days,
       ROUND(AVG(promised_days), 2) AS promised_days
FROM support.deliveries
WHERE period IS NOT NULL
GROUP BY period ORDER BY period;
