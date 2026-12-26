SET mapreduce.framework.name=yarn;
SET hive.cli.print.header=true;

SELECT delivery_period, is_late, COUNT(*) AS orders,
       ROUND(AVG(approval_days), 2) AS avg_approval,
       ROUND(AVG(handover_days), 2) AS avg_handover,
       ROUND(AVG(transit_days), 2) AS avg_transit
FROM support.deliveries
WHERE delivery_period <> ''
GROUP BY delivery_period, is_late
ORDER BY delivery_period, is_late;