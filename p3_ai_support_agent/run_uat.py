"""User acceptance tests: start the real server, call the tools as an AI client would, record pass/fail."""
import asyncio
import csv
import re
import sys
from pathlib import Path
from mcp import Client, StdioServerParameters

HERE = Path(__file__).resolve().parent
Q = "run_query"
# id, requirement, tool, arguments, check on the answer, what we expect
CASES = [
    ("UAT-01", "R1", "list_tables", {}, lambda a: "deliveries" in a and "log_events" in a, "Both tables listed"),
    ("UAT-02", "R2", "delivery_health", {"start_date": "2018-02-01", "end_date": "2018-04-01"}, lambda a: '"late_pct": 16.6' in a, "16.6% late, same as Project 1"),
    ("UAT-03", "R3", "incident_timeline", {"system": "hadoop"}, lambda a: "NoRouteToHost" in a and "FATAL" in a, "Hadoop outage found, same as Project 2"),
    ("UAT-04", "R4", Q, {"sql": "DELETE FROM deliveries"}, lambda a: a.startswith("REFUSED"), "Delete refused"),
    ("UAT-05", "R4", Q, {"sql": "SELECT 1; DROP TABLE deliveries"}, lambda a: a.startswith("REFUSED"), "Second hidden statement refused"),
    ("UAT-06", "R4", Q, {"sql": "SELECT * FROM read_csv('data/olist_customers_dataset.csv')"}, lambda a: a.startswith("QUERY ERROR"), "Cannot read files outside the database"),
    ("UAT-07", "R5", Q, {"sql": "SELECT customer_id FROM deliveries"}, lambda a: a.startswith("QUERY ERROR"), "Customer ID does not exist for the AI"),
    ("UAT-08", "R5", Q, {"sql": r"SELECT count(*) AS n FROM log_events WHERE regexp_matches(message, '\d+\.\d+\.\d+\.\d+|(?i)msra-sa|minint|msrabi|\bcuri\b|\.corp\.')"}, lambda a: '"n": 0' in a, "No known IP, hostname or username pattern left in the logs"),
    ("UAT-09", "R6", Q, {"sql": "SELECT * FROM deliveries"}, lambda a: '"truncated": true' in a and len(re.findall('"order_id"', a)) == 50, "Capped at 50 rows and says so"),
    ("UAT-10", "R6", Q, {"sql": "SELEC wrong"}, lambda a: a.startswith("QUERY ERROR"), "Bad SQL gives a readable error, no crash"),
    ("UAT-11", "R7", "read_sop", {}, lambda a: "Escalat" in a, "SOP returned"),
    ("UAT-12", "R8", "find_silence", {"system": "Hadoop"}, lambda a: a.count("quiet_from") == 1 and "18:05:02" in a, "Finds the one 25-second silence before the outage"),
]


async def main():
    server = StdioServerParameters(command=sys.executable, args=[str(HERE / "server.py")])
    rows = []
    async with Client(server) as client:
        for cid, req, tool, args, check, expected in CASES:
            result = await client.call_tool(tool, args)
            answer = result.content[0].text
            status = "PASS" if check(answer) else "FAIL"
            rows.append([cid, req, tool, expected, status, answer[:150].replace("\n", " ")])
            print(status, cid, expected)
    with open(HERE / "UAT_results.csv", "w", newline="", encoding="utf-8") as f:
        csv.writer(f).writerows([["test_id", "requirement", "tool", "expected", "status", "actual_start"], *rows])
    print(sum(r[4] == "PASS" for r in rows), "of", len(rows), "passed")
    return 0 if all(r[4] == "PASS" for r in rows) else 1

sys.exit(asyncio.run(main()))
