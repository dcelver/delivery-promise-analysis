"""Run the SQL files in order and export results and Power BI tables."""
from pathlib import Path

import duckdb
import pandas as pd

ANALYSES = [
    "02_data_quality", "04_promise_gap", "05_same_speed_comparison", "06_survey_timing",
    "07_where_delays_happen", "08_promise_simulation", "09_monthly_trend",
]
MODEL_TABLES = ["fct_orders", "dim_date", "dim_state", "dim_promise_gap", "param_shift"]

con = duckdb.connect("olist.duckdb")
for script in ["01_load_raw", "03_star_schema"]:
    con.execute(Path(f"sql/{script}.sql").read_text())

for name in ANALYSES:
    df = con.execute(Path(f"sql/{name}.sql").read_text()).df()
    df.to_csv(f"results/{name}.csv", index=False)
    print(f"\n{name}\n{df.to_string(index=False)}")

with pd.ExcelWriter("powerbi/olist_model.xlsx", engine="xlsxwriter",
                    datetime_format="yyyy-mm-dd") as writer:
    for table in MODEL_TABLES:
        df = con.execute(f"SELECT * FROM {table}").df()
        df.to_excel(writer, sheet_name=table, index=False)
        rows, cols = df.shape
        writer.sheets[table].add_table(
            0, 0, rows, cols - 1,
            {"name": table, "columns": [{"header": c} for c in df.columns]},
        )
