# Power BI model

Source: `olist_model.xlsx`, one sheet per table, exported by `run_all.py`.

## Relationships (all one-to-many, single direction)

| Dimension | Fact |
|---|---|
| `dim_date[date_key]` | `fct_orders[purchase_date]` |
| `dim_state[state_code]` | `fct_orders[customer_state]` |
| `dim_promise_gap[gap_bucket_id]` | `fct_orders[gap_bucket_id]` |

`param_shift` stays disconnected. It only feeds the what-if slicer.

Sort `dim_promise_gap[gap_bucket]` by `gap_bucket_id` and `dim_date[month_label]` by `year_month`.

## Check values

With no filters applied, the measures must match the SQL output.

| Measure | Expected |
|---|---|
| Orders | 96,203 |
| Late Orders | 6,531 |
| Late Rate | 6.8% |
| Avg Review Score | 4.16 |
| Score On Time | 4.29 |
| Score Late | 2.27 |
| Late Share of One Star | 36.8% |
| Simulated Late Rate, shift -3 | 11.3% |
