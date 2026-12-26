SET mapreduce.framework.name=local;
SET hive.cli.print.header=true;

CREATE DATABASE IF NOT EXISTS support;

CREATE EXTERNAL TABLE IF NOT EXISTS support.deliveries (
  order_id        STRING,
  state           STRING,
  purchased_at    STRING,
  approval_days   DOUBLE,
  handover_days   DOUBLE,
  transit_days    DOUBLE,
  promised_days   INT,
  days_vs_promise INT,
  is_late         INT,
  delivery_period STRING
)
ROW FORMAT DELIMITED FIELDS TERMINATED BY ','
STORED AS TEXTFILE
LOCATION '/user/shreeya/deliveries'
TBLPROPERTIES ('skip.header.line.count'='1');

-- Check 1: did every row load?
SELECT COUNT(*) AS total_rows FROM support.deliveries;

-- Check 2: same question as Project 1
SELECT delivery_period, COUNT(*) AS orders, SUM(is_late) AS late_orders,
       ROUND(100 * AVG(is_late), 1) AS late_pct,
       ROUND(AVG(transit_days), 2) AS avg_transit_days,
       ROUND(AVG(promised_days), 2) AS avg_promised_days
FROM support.deliveries
WHERE delivery_period LIKE '%before' OR delivery_period LIKE '%incident' OR delivery_period LIKE '%after'
GROUP BY delivery_period
ORDER BY delivery_period;

-- Check 3: worst states during the incident
SELECT state, orders, late_pct, RANK() OVER (ORDER BY late_pct DESC) AS late_rank
FROM (
  SELECT state, COUNT(*) AS orders, ROUND(100 * AVG(is_late), 1) AS late_pct
  FROM support.deliveries
  WHERE delivery_period LIKE '%incident'
  GROUP BY state
  HAVING COUNT(*) >= 100
) s
ORDER BY late_rank
LIMIT 5;