-- Load raw CSVs into the "olist" schema.
-- Free-text review comments are deliberately NOT loaded (data minimisation: they can contain personal data).
CREATE SCHEMA IF NOT EXISTS olist;
CREATE OR REPLACE TABLE olist.orders      AS SELECT * FROM read_csv_auto('data/olist_orders_dataset.csv');
CREATE OR REPLACE TABLE olist.order_items AS SELECT * FROM read_csv_auto('data/olist_order_items_dataset.csv');
CREATE OR REPLACE TABLE olist.customers   AS SELECT * FROM read_csv_auto('data/olist_customers_dataset.csv');
CREATE OR REPLACE TABLE olist.sellers     AS SELECT * FROM read_csv_auto('data/olist_sellers_dataset.csv');
CREATE OR REPLACE TABLE olist.reviews     AS
SELECT review_id, order_id, review_score, review_creation_date
FROM read_csv_auto('data/olist_order_reviews_dataset.csv');

-- One row per delivered order, with the journey split into three legs:
-- approval -> seller handover -> carrier transit
CREATE OR REPLACE VIEW olist.deliveries AS
SELECT o.order_id,
       c.customer_state AS state,
       o.order_purchase_timestamp AS purchased_at,
       date_diff('minute', o.order_purchase_timestamp, o.order_approved_at) / 1440.0           AS approval_days,
       date_diff('minute', o.order_approved_at, o.order_delivered_carrier_date) / 1440.0       AS handover_days,
       date_diff('minute', o.order_delivered_carrier_date, o.order_delivered_customer_date) / 1440.0 AS transit_days,
       date_diff('day', o.order_purchase_timestamp::DATE, o.order_estimated_delivery_date::DATE) AS promised_days,
       date_diff('day', o.order_estimated_delivery_date::DATE, o.order_delivered_customer_date::DATE) AS days_vs_promise,
       (o.order_delivered_customer_date::DATE > o.order_estimated_delivery_date::DATE)::INT    AS is_late,
       CASE WHEN o.order_purchase_timestamp >= '2017-12-01' AND o.order_purchase_timestamp < '2018-02-01' THEN '1 before'
            WHEN o.order_purchase_timestamp >= '2018-02-01' AND o.order_purchase_timestamp < '2018-04-01' THEN '2 incident'
            WHEN o.order_purchase_timestamp >= '2018-04-01' AND o.order_purchase_timestamp < '2018-06-01' THEN '3 after'
       END AS period
FROM olist.orders o
JOIN olist.customers c USING (customer_id)
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL;
