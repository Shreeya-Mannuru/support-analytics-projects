"""Builds agent.duckdb: a separate, reduced copy of the data that the AI is allowed to see.
Privacy by design (GDPR data minimisation): customer IDs and zip codes are never copied in,
and hostnames, IPs and usernames in log messages are masked BEFORE the AI can read them."""
from pathlib import Path
import duckdb

ROOT = Path(__file__).resolve().parent.parent
target = ROOT / "agent.duckdb"
target.unlink(missing_ok=True)

con = duckdb.connect(str(target))
con.execute(f"ATTACH '{(ROOT / 'support.duckdb').as_posix()}' AS src (READ_ONLY)")
con.execute("""
CREATE TABLE deliveries AS
SELECT order_id, state, purchased_at, handover_days, transit_days, promised_days, days_vs_promise, is_late
FROM src.olist.deliveries""")
MASK = "message"
for pattern, label in [(r"\d{1,3}(\.\d{1,3}){3}", "<IP>"),
                       (r"(?i)(msra-sa-\d+|minint-\w+)(\.[a-z0-9.-]+)?", "<HOST>"),
                       (r"(?i)[a-z0-9-]+\.[a-z0-9-]+\.corp\.[a-z0-9.-]+", "<HOST>"),
                       (r"(?i)\b(msrabi|curi)\b", "<USER>"),
                       (r"\b[0-9a-f]{32}\b", "<ID>")]:
    MASK = f"regexp_replace({MASK}, '{pattern}', '{label}', 'g')"
con.execute(f"""
CREATE TABLE log_events AS
SELECT system, ts, level, split_part(component, '.', -1) AS component, {MASK} AS message
FROM src.logs.events""")
print(con.execute("SELECT table_name, estimated_size AS row_count FROM duckdb_tables() WHERE database_name = 'agent'").df().to_string(index=False))
con.close()
