# The cost of a broken delivery promise

SQL and Power BI analysis of 96,203 delivered orders from Olist, a Brazilian e-commerce marketplace (January 2017 to August 2018).

**Question:** customers see an estimated delivery date at checkout. What happens to their review when the parcel beats that date, and when it misses it?

![Average review score by delivery date relative to the promised date](images/promise_gap.png)

## Findings

1. **The effect is lopsided.** Orders arriving 8 to 14 days early score 0.28 points above orders arriving on the promised day. Orders arriving 4 to 7 days late score 1.93 points below them. This pattern is consistent with loss aversion around a reference point, here the promised date.
2. **Late orders are 6.8% of orders but 36.8% of one-star reviews.**
3. **It is not only about slow delivery.** Among orders that took 15 to 21 days, those that kept their promise average 4.16 and those that broke it average 2.94.
4. **Many unhappy customers are asked too soon.** 74% of late orders with a review got the survey before the parcel arrived. At exactly 4 days late, those customers gave 2.23 on average, against 3.81 for customers surveyed on or after delivery.
5. **Delays are concentrated.** São Paulo, Rio de Janeiro and Minas Gerais account for 59% of late orders. Rio's late rate is 12.1%, against 4.5% in São Paulo.

## Recommendations

| Action | Why |
|---|---|
| Send the review survey only after confirmed delivery | Surveys sent while the customer is still waiting come with much lower scores. Test this with an A/B test, because the gap is observational. |
| Message customers before the promised date passes, starting with Rio de Janeiro | The steepest fall in scores comes between 1-3 and 4-7 days late, so there is a short window to act. |
| Do not shorten delivery promises across the board | The average promise is 24.3 days and the average delivery takes 12.5, which looks like room to cut. Cutting every promise by 3 days would raise the late rate from 6.8% to 11.3%. Adjust by route instead. |

## Power BI report

Three pages built on a star schema with 14 DAX measures. Every measure was reconciled against the SQL output before building visuals (see `powerbi/model.md`).

**Overview:** headline KPIs, review score by delivery vs promised date, monthly late rate, region filter.
![Overview page](images/report-1.png)

**Where delays happen:** late orders by state (volume) and late rate by region (rate).
![Where delays happen page](images/report-2.png)

**Survey timing and promise length:** review score by survey timing at each day of delay, and a what-if curve for moving every promised date.
![Survey timing page](images/report-3.png)

The full report is in `powerbi/Olist_Delivery_Promise.pdf`.

## How it is built

| File | Content |
|---|---|
| `sql/01_load_raw.sql` | Load source files |
| `sql/02_data_quality.sql` | Eight checks and how each issue is handled |
| `sql/03_star_schema.sql` | One fact table, three dimensions, one what-if table |
| `sql/04` to `sql/09` | Analysis queries, one question per file |
| `powerbi/` | Model tables, relationships, DAX measures, check values, report PDF |
| `results/` | Output of every analysis query |

SQL runs on DuckDB. To reproduce:

```bash
git clone https://github.com/olist/work-at-olist-data
mkdir -p data && cp work-at-olist-data/datasets/*.csv data/
pip install -r requirements.txt
python run_all.py
python make_chart.py
```

## Limitations

- The data is observational. Late orders may differ from on-time orders in ways not measured here, such as product type or seller quality.
- Only delivered orders are included, so cancelled and lost orders are missing and the real cost of delays is probably higher.
- The simulation keeps actual delivery dates fixed. It does not model how a different promise would change conversion or seller behaviour.
- Orders with several items take category and seller state from the most expensive item.

Data: [olist/work-at-olist-data](https://github.com/olist/work-at-olist-data), MIT License.
