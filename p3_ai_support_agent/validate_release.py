"""Release validation: one GO / NO-GO decision before a new version is used.
1. Reconciliation: did all the data arrive?  2. Privacy: did the masking fix work?  3. Regression: do all UAT cases still pass?"""
import csv
import subprocess
import sys
from pathlib import Path
import duckdb

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
con = duckdb.connect(":memory:")
con.execute(f"ATTACH '{(ROOT / 'support.duckdb').as_posix()}' AS src (READ_ONLY)")
con.execute(f"ATTACH '{(ROOT / 'agent.duckdb').as_posix()}' AS agent (READ_ONLY)")
one = lambda sql: con.execute(sql).fetchone()[0]

LEAK = r"(?i)\d{1,3}(\.\d{1,3}){3}|msra-sa|minint|msrabi|\bcuri\b|\.corp\."
# The masking rules as they were in v1.0, kept here to measure the improvement
old = "message"
for pattern in [r"\d{1,3}(\.\d{1,3}){3}", r"(?i)(msra-sa-\d+|minint-\w+)(\.[a-z0-9.-]+)?", r"(?i)msrabi"]:
    old = f"regexp_replace({old}, '{pattern}', '#', 'g')"
leaks_v10 = one(f"SELECT count(*) FROM src.logs.events WHERE regexp_matches({old}, '{LEAK}')")
leaks_now = one(f"SELECT count(*) FROM agent.log_events WHERE regexp_matches(message, '{LEAK}')")

checks = []
def check(name, expected, actual):
    checks.append([name, expected, actual, "PASS" if expected == actual else "FAIL"])

check("Delivery rows match source", one("SELECT count(*) FROM src.olist.deliveries"), one("SELECT count(*) FROM agent.deliveries"))
check("Late-order total matches source", one("SELECT sum(is_late)::BIGINT FROM src.olist.deliveries"), one("SELECT sum(is_late)::BIGINT FROM agent.deliveries"))
check("Log rows match source", one("SELECT count(*) FROM src.logs.events"), one("SELECT count(*) FROM agent.log_events"))
check("Log lines with known sensitive patterns", 0, leaks_now)
con.close()
uat = subprocess.run([sys.executable, str(HERE / "run_uat.py")], capture_output=True, text=True)
check("UAT regression (exit code)", 0, uat.returncode)

for c in checks:
    print(f"{c[3]}  {c[0]}: expected {c[1]}, got {c[2]}")
print(f"Info: v1.0 masking left {leaks_v10} log lines exposed; this version leaves {leaks_now}.")
with open(HERE / "release_validation.csv", "w", newline="", encoding="utf-8") as f:
    csv.writer(f).writerows([["check", "expected", "actual", "status"], *checks])
ok = all(c[3] == "PASS" for c in checks)
print("\nDECISION:", "GO" if ok else "NO-GO")
sys.exit(0 if ok else 1)
