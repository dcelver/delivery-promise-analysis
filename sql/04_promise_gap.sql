-- 04_promise_gap.sql
-- Does beating the promise help as much as missing it hurts?

WITH by_bucket AS (
    SELECT
        g.gap_bucket_id,
        g.gap_bucket,
        COUNT(*)                                             AS orders,
        AVG(f.review_score)                                  AS avg_score,
        1.96 * STDDEV(f.review_score) / SQRT(COUNT(f.review_score)) AS ci_95,
        AVG(CASE WHEN f.review_score = 1 THEN 1.0
                 WHEN f.review_score IS NOT NULL THEN 0 END) AS one_star_rate
    FROM fct_orders AS f
    JOIN dim_promise_gap AS g USING (gap_bucket_id)
    GROUP BY ALL
)
SELECT
    gap_bucket_id,
    gap_bucket,
    orders,
    ROUND(100.0 * orders / SUM(orders) OVER (), 1) AS pct_of_orders,
    ROUND(avg_score, 2)                            AS avg_score,
    ROUND(ci_95, 2)                                AS ci_95,
    ROUND(avg_score - MAX(CASE WHEN gap_bucket_id = 4 THEN avg_score END) OVER (), 2)
                                                   AS score_vs_on_the_day,
    ROUND(100 * one_star_rate, 1)                  AS one_star_pct
FROM by_bucket
ORDER BY gap_bucket_id;
