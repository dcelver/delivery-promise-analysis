-- 08_promise_simulation.sql
-- What if every promised date moved by N days? Actual delivery dates stay fixed.
-- Negative = shorter promise shown at checkout, positive = longer promise.

WITH scenarios AS (
    SELECT UNNEST([-10, -7, -5, -3, 0, 3, 5, 7]) AS shift_days
)
SELECT
    s.shift_days,
    ROUND(AVG(f.promised_days + s.shift_days), 1) AS avg_promised_days,
    ROUND(100 * AVG(CASE WHEN f.promise_gap_days > s.shift_days THEN 1.0 ELSE 0 END), 1) AS late_pct,
    COUNT(*) FILTER (WHERE f.promise_gap_days > s.shift_days) AS late_orders
FROM fct_orders AS f
CROSS JOIN scenarios AS s
GROUP BY s.shift_days
ORDER BY s.shift_days;
