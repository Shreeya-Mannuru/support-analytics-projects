-- Is it one region or everywhere? Late orders above what the "before" rate would have produced, ranked.
WITH s AS (
    SELECT state,
           count(*)          FILTER (period = '2 incident') AS incident_orders,
           100.0 * avg(is_late) FILTER (period = '1 before')   AS late_before,
           100.0 * avg(is_late) FILTER (period = '2 incident') AS late_incident,
           avg(transit_days) FILTER (period = '2 incident') - avg(transit_days) FILTER (period = '1 before') AS extra_transit_days
    FROM olist.deliveries GROUP BY state
), x AS (
    SELECT *, incident_orders * (late_incident - late_before) / 100 AS excess_late
    FROM s WHERE incident_orders >= 100
)
SELECT state, incident_orders, round(late_before, 1) AS late_pct_before, round(late_incident, 1) AS late_pct_incident,
       round(extra_transit_days, 1) AS extra_transit_days, round(excess_late) AS excess_late_orders,
       round(100 * excess_late / sum(excess_late) OVER (), 1) AS share_of_excess_pct,
       rank() OVER (ORDER BY excess_late DESC) AS rnk
FROM x ORDER BY rnk;
