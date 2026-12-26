-- 03_star_schema.sql
-- Star schema used by both the SQL analysis and the Power BI model.
-- fct_orders grain: one row per delivered order, Jan 2017 to Aug 2018.

CREATE OR REPLACE TABLE dim_date AS
SELECT
    CAST(d AS DATE)          AS date_key,
    YEAR(d)                  AS year,
    MONTH(d)                 AS month_number,
    STRFTIME(d, '%b %Y')     AS month_label,
    YEAR(d) * 100 + MONTH(d) AS year_month
FROM generate_series(TIMESTAMP '2017-01-01', TIMESTAMP '2018-08-31', INTERVAL 1 DAY) AS t(d);

CREATE OR REPLACE TABLE dim_state AS
SELECT
    state_code,
    CASE
        WHEN state_code IN ('SP', 'RJ', 'MG', 'ES')                                     THEN 'Southeast'
        WHEN state_code IN ('PR', 'SC', 'RS')                                           THEN 'South'
        WHEN state_code IN ('DF', 'GO', 'MT', 'MS')                                     THEN 'Central-West'
        WHEN state_code IN ('BA', 'PE', 'CE', 'MA', 'PB', 'RN', 'AL', 'SE', 'PI')       THEN 'Northeast'
        ELSE 'North'
    END AS region
FROM (SELECT DISTINCT customer_state AS state_code FROM raw_customers);

-- Ordered buckets for the gap between the promised and the actual delivery date.
CREATE OR REPLACE TABLE dim_promise_gap (
    gap_bucket_id INTEGER, gap_bucket VARCHAR, min_days INTEGER, max_days INTEGER
);
INSERT INTO dim_promise_gap VALUES
    (1, '15+ days early',  -9999, -15),
    (2, '8-14 days early',   -14,  -8),
    (3, '1-7 days early',     -7,  -1),
    (4, 'On the day',          0,   0),
    (5, '1-3 days late',       1,   3),
    (6, '4-7 days late',       4,   7),
    (7, '8+ days late',        8, 9999);

CREATE OR REPLACE TABLE fct_orders AS
WITH latest_review AS (
    SELECT order_id, review_score, review_creation_date
    FROM raw_reviews
    QUALIFY ROW_NUMBER() OVER (
        PARTITION BY order_id
        ORDER BY review_answer_timestamp DESC, review_id
    ) = 1
),
order_totals AS (
    SELECT
        order_id,
        SUM(price)               AS item_value,
        SUM(freight_value)       AS freight_value,
        MAX(shipping_limit_date) AS shipping_limit_date
    FROM raw_order_items
    GROUP BY order_id
),
-- An order can hold several items. Its most expensive item gives category and seller.
main_item AS (
    SELECT
        i.order_id,
        COALESCE(p.product_category_name, 'unknown') AS main_category,
        s.seller_state
    FROM raw_order_items AS i
    LEFT JOIN raw_products AS p USING (product_id)
    LEFT JOIN raw_sellers  AS s USING (seller_id)
    QUALIFY ROW_NUMBER() OVER (
        PARTITION BY i.order_id ORDER BY i.price DESC, i.order_item_id
    ) = 1
),
base AS (
    SELECT
        o.order_id,
        CAST(o.order_purchase_timestamp AS DATE)      AS purchase_date,
        CAST(o.order_delivered_customer_date AS DATE) AS delivered_date,
        CAST(o.order_estimated_delivery_date AS DATE) AS promised_date,
        c.customer_state,
        m.seller_state,
        m.main_category,
        t.item_value,
        t.freight_value,
        CASE WHEN o.order_delivered_carrier_date >= o.order_purchase_timestamp
             THEN DATE_DIFF('day', CAST(o.order_purchase_timestamp AS DATE),
                                   CAST(o.order_delivered_carrier_date AS DATE))
        END AS handling_days,
        o.order_delivered_carrier_date > t.shipping_limit_date AS seller_missed_deadline,
        r.review_score,
        CAST(r.review_creation_date AS DATE) AS survey_date
    FROM raw_orders AS o
    JOIN raw_customers      AS c USING (customer_id)
    JOIN order_totals       AS t USING (order_id)
    JOIN main_item          AS m USING (order_id)
    LEFT JOIN latest_review AS r USING (order_id)
    WHERE o.order_status = 'delivered'
      AND o.order_delivered_customer_date IS NOT NULL
      AND o.order_purchase_timestamp >= '2017-01-01'
      AND o.order_purchase_timestamp <  '2018-09-01'
),
measured AS (
    SELECT
        *,
        DATE_DIFF('day', purchase_date, delivered_date) AS delivery_days,
        DATE_DIFF('day', purchase_date, promised_date)  AS promised_days,
        DATE_DIFF('day', promised_date, delivered_date) AS promise_gap_days
    FROM base
)
SELECT
    m.*,
    g.gap_bucket_id,
    CASE WHEN m.promise_gap_days > 0 THEN 1 ELSE 0 END AS is_late,
    CASE WHEN m.survey_date < m.delivered_date THEN 1
         WHEN m.survey_date IS NOT NULL        THEN 0 END AS surveyed_before_delivery
FROM measured AS m
JOIN dim_promise_gap AS g
  ON m.promise_gap_days BETWEEN g.min_days AND g.max_days;

-- Disconnected table behind the what-if slicer in Power BI.
CREATE OR REPLACE TABLE param_shift AS
SELECT CAST(d AS INTEGER) AS shift_days FROM generate_series(-10, 7) AS t(d);
