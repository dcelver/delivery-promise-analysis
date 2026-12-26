-- 06_survey_timing.sql
-- The review survey can go out before a late parcel arrives.
-- Compare scores by survey timing at the same exact delay, so that longer delays
-- are not mistaken for an effect of survey timing.

SELECT
    promise_gap_days AS days_late,
    COUNT(*) AS reviewed_orders,
    COUNT(*) FILTER (WHERE surveyed_before_delivery = 1) AS surveyed_before,
    COUNT(*) FILTER (WHERE surveyed_before_delivery = 0) AS surveyed_after,
    ROUND(AVG(review_score) FILTER (WHERE surveyed_before_delivery = 1), 2) AS score_if_before,
    ROUND(AVG(review_score) FILTER (WHERE surveyed_before_delivery = 0), 2) AS score_if_after
FROM fct_orders
WHERE review_score IS NOT NULL
  AND promise_gap_days BETWEEN 1 AND 7
GROUP BY promise_gap_days
ORDER BY promise_gap_days;
