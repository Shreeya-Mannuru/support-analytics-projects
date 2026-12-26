-- Hypothesis test: is the delay in approval, seller handover, or carrier transit? Or did the promise get shorter?
SELECT period, count(*) AS orders, sum(is_late)::BIGINT AS late_orders,
       round(100.0 * avg(is_late), 1) AS late_pct,
       round(avg(approval_days), 2) AS approval_days,
       round(avg(handover_days), 2) AS handover_days,
       round(avg(transit_days), 2)  AS transit_days,
       round(avg(promised_days), 2) AS promised_days
FROM olist.deliveries WHERE period IS NOT NULL
GROUP BY period ORDER BY period;
