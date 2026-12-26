-- 05_same_speed_comparison.sql
-- Late orders are also slow orders. To separate the two, compare late and on-time
-- orders that took a similar number of days to arrive.

WITH grouped AS (
    SELECT
        CASE
            WHEN delivery_days <= 7  THEN '1) up to 7 days'
            WHEN delivery_days <= 14 THEN '2) 8-14 days'
            WHEN delivery_days <= 21 THEN '3) 15-21 days'
            WHEN delivery_days <= 30 THEN '4) 22-30 days'
            ELSE                          '5) over 30 days'
        END AS delivery_time,
        is_late,
        review_score
    FROM fct_orders
    WHERE review_score IS NOT NULL
)
SELECT
    delivery_time,
    COUNT(*) FILTER (WHERE is_late = 0)                    AS on_time_orders,
    COUNT(*) FILTER (WHERE is_late = 1)                    AS late_orders,
    ROUND(AVG(review_score) FILTER (WHERE is_late = 0), 2) AS on_time_score,
    ROUND(AVG(review_score) FILTER (WHERE is_late = 1), 2) AS late_score,
    ROUND(AVG(review_score) FILTER (WHERE is_late = 1)
        - AVG(review_score) FILTER (WHERE is_late = 0), 2) AS difference
FROM grouped
GROUP BY delivery_time
ORDER BY delivery_time;
