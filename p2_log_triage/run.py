"""PROJECT 2 - Loads four systems' logs into one table and runs the investigation queries."""
import os
from pathlib import Path
import duckdb

HERE = Path(__file__).resolve().parent
os.chdir(HERE.parent)
OUT = HERE / "output"
OUT.mkdir(exist_ok=True)

con = duckdb.connect("support.duckdb")
con.execute((HERE / "sql/01_load.sql").read_text(encoding="utf-8"))
for f in sorted((HERE / "sql").glob("0[2-9]_*.sql")):
    df = con.execute(f.read_text(encoding="utf-8")).df()
    df.to_csv(OUT / f"{f.stem}.csv", index=False)
    print(f"\n=== {f.stem} ===\n{df.to_string(index=False)}")
con.close()
print("\nDone. Results are in", OUT)
