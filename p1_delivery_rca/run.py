"""PROJECT 1 - Runs every SQL file in order, then writes an Excel report, a chart and CSVs for Power BI."""
import os
from pathlib import Path
import duckdb
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import pandas as pd
from openpyxl.styles import Font, PatternFill
from openpyxl.utils import get_column_letter

HERE = Path(__file__).resolve().parent
os.chdir(HERE.parent)                      # so 'data/...' paths in the SQL work from anywhere
OUT = HERE / "output"
OUT.mkdir(exist_ok=True)

con = duckdb.connect("support.duckdb")
con.execute((HERE / "sql/01_load.sql").read_text(encoding="utf-8"))

results = {}
for f in sorted((HERE / "sql").glob("0[2-9]_*.sql")):
    df = con.execute(f.read_text(encoding="utf-8")).df()
    results[f.stem[3:]] = df
    df.to_csv(OUT / f"{f.stem}.csv", index=False)
    print(f"\n=== {f.stem} ===\n{df.to_string(index=False)}")

# Order-level file for the Power BI dashboard
con.execute("SELECT * FROM olist.deliveries").df().to_csv(OUT / "powerbi_deliveries.csv", index=False)
# Same data as Parquet (compressed, column-based): the format cloud warehouses prefer
con.execute(f"COPY (SELECT * FROM olist.deliveries) TO '{(OUT / 'deliveries.parquet').as_posix()}' (FORMAT parquet)")

with pd.ExcelWriter(OUT / "delivery_rca_report.xlsx", engine="openpyxl") as xl:
    for name, df in results.items():
        df.to_excel(xl, sheet_name=name, index=False)
        ws = xl.sheets[name]
        ws.freeze_panes = "A2"
        for i, col in enumerate(df.columns, 1):
            ws.cell(1, i).font = Font(bold=True, color="FFFFFF")
            ws.cell(1, i).fill = PatternFill("solid", fgColor="1F3A5F")
            ws.column_dimensions[get_column_letter(i)].width = max(len(str(col)), *(len(str(v)) for v in df[col])) + 3
            if "date" in str(df[col].dtype) or col == "week_start":
                for r in range(2, len(df) + 2):
                    ws.cell(r, i).number_format = "yyyy-mm-dd"
                ws.column_dimensions[get_column_letter(i)].width = 13

w = results["weekly_trend"]
fig, ax = plt.subplots(figsize=(10, 4.5))
ax.plot(w.week_start, w.late_pct, color="#1F3A5F", lw=2, label="Late deliveries")
ax.plot(w.week_start, w.prior_8wk_late_pct, color="#999999", ls="--", label="Average of prior 8 weeks")
ax.axvspan(pd.Timestamp("2018-02-01"), pd.Timestamp("2018-04-01"), color="#D1495B", alpha=0.15, label="Incident period")
ax.set(title="Late deliveries by purchase week", ylabel="% of delivered orders", ylim=(0, None))
ax.spines[["top", "right"]].set_visible(False)
ax.legend(frameon=False)
fig.tight_layout()
fig.savefig(OUT / "late_trend.png", dpi=150)
con.close()
print("\nDone. Open the files in", OUT)
