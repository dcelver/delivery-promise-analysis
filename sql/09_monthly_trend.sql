-- 09_monthly_trend.sql
-- Monthly late rate and score, with the change against the previous month.

WITH monthly AS (
    SELECT
        d.year_month,
        d.month_label,
        COUNT(*)            AS orders,
        AVG(f.is_late)      AS late_rate,
        AVG(f.review_score) AS avg_score
    FROM fct_orders AS f
    JOIN dim_date   AS d ON d.date_key = f.purchase_date
    GROUP BY ALL
)
SELECT
    year_month,
    month_label,
    orders,
    ROUND(100 * late_rate, 1) AS late_pct,
    ROUND(100 * (late_rate - LAG(late_rate) OVER (ORDER BY year_month)), 1) AS late_pct_change,
    ROUND(avg_score, 2)       AS avg_score
FROM monthly
ORDER BY year_month;
