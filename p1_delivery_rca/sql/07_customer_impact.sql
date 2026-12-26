-- Does lateness matter to customers? Some orders have several reviews, so keep only the latest (ROW_NUMBER dedup).
WITH latest AS (
    SELECT order_id, review_score,
           row_number() OVER (PARTITION BY order_id ORDER BY review_creation_date DESC, review_id) AS rn
    FROM olist.reviews
)
SELECT CASE WHEN is_late = 1 THEN 'Late' ELSE 'On time' END AS delivery, count(*) AS reviewed_orders,
       round(avg(review_score), 2) AS avg_score,
       round(100.0 * avg((review_score <= 2)::INT), 1) AS pct_1_or_2_star
FROM olist.deliveries JOIN latest USING (order_id)
WHERE rn = 1 GROUP BY 1 ORDER BY 1;
