-- 07_where_delays_happen.sql
-- Which customer states carry the most late orders, and did the seller hand over late?

WITH by_state AS (
    SELECT
        s.region,
        f.customer_state,
        COUNT(*)             AS orders,
        CAST(SUM(f.is_late) AS INTEGER) AS late_orders,
        AVG(f.is_late)       AS late_rate,
        AVG(f.delivery_days) AS avg_delivery_days,
        AVG(f.promised_days) AS avg_promised_days,
        AVG(CASE WHEN f.seller_missed_deadline THEN 1.0 ELSE 0 END)
            FILTER (WHERE f.is_late = 1) AS late_with_seller_delay
    FROM fct_orders AS f
    JOIN dim_state  AS s ON s.state_code = f.customer_state
    GROUP BY ALL
)
SELECT
    region,
    customer_state,
    orders,
    late_orders,
    ROUND(100 * late_rate, 1)              AS late_pct,
    RANK() OVER (ORDER BY late_rate DESC)  AS late_rate_rank,
    ROUND(avg_delivery_days, 1)            AS avg_delivery_days,
    ROUND(avg_promised_days, 1)            AS avg_promised_days,
    ROUND(100 * late_with_seller_delay, 1) AS pct_late_with_seller_delay,
    ROUND(100.0 * SUM(late_orders) OVER (ORDER BY late_orders DESC, customer_state)
        / SUM(late_orders) OVER (), 1)     AS cumulative_pct_of_late_orders
FROM by_state
ORDER BY late_orders DESC, customer_state;
