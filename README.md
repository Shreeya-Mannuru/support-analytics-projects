# Support Analytics: three connected investigations

Three projects on one platform, using real public data: investigate a business problem, investigate a system failure, then build an AI assistant that speeds up both.

| Project | Question | Answer |
|---|---|---|
| [1. Delivery RCA](p1_delivery_rca/RCA_report.md) | Why did late deliveries jump from 6.5% to 16.6%? | Carrier transit slowed, and a shorter promise removed the safety margin |
| [2. Log triage](p2_log_triage/incident_report.md) | Why did a Hadoop job fail? | It lost the network path to one host that ran two critical services |
| [3. AI support assistant](p3_ai_support_agent/requirements_and_uat.md) | Can AI speed up investigations safely? | MCP server with 6 read-only tools and masked data, 12/12 acceptance tests passed |

![Late deliveries by week](p1_delivery_rca/output/late_trend.png)

## How the work is documented
- [Support request lifecycle](docs/support_request_lifecycle.md): process flow and a worked example
- [SOP](p2_log_triage/SOP_log_incident.md) and [knowledge base](docs/knowledge_base.md)
- [Requirements and UAT](p3_ai_support_agent/requirements_and_uat.md)
- [Improvement log](docs/improvement_log.md): what changed between versions, with measurements

## The assistant in use
![Claude Desktop investigating the delivery problem](p3_ai_support_agent/claude_desktop_demo.png)

## Cloud check
The delivery data was also loaded into Google BigQuery, where the same query gives the same result as the local run.

![BigQuery result](p1_delivery_rca/cloud/bigquery_result.png)

## Hadoop and Hive check
The delivery data was also stored in HDFS and queried through a Hive external table on a single-machine setup. The [main checks](p1_delivery_rca/hive/deliveries_check.hql) match the local and BigQuery results.

![Hive result, local mode](p1_delivery_rca/hive/hive_local.png)

A [second query](p1_delivery_rca/hive/stage_check.hql) ran as MapReduce jobs on YARN. During the incident, late orders averaged 30.61 days in transit, against 9.69 days for on-time orders.

![Hive query run through YARN](p1_delivery_rca/hive/hive_yarn.png)

## File structure
```
support-analytics-projects/
├── 00_get_data.py              downloads the public datasets
├── requirements.txt
├── docs/                       request lifecycle, knowledge base, improvement log
├── p1_delivery_rca/
│   ├── RCA_report.md           findings and recommendations
│   ├── run.py                  runs the SQL files in order
│   ├── sql/                    load, quality checks and analysis queries
│   ├── output/                 result tables, chart and Excel report
│   ├── cloud/                  BigQuery query and screenshot
│   └── hive/                   Hive queries and screenshots
├── p2_log_triage/
│   ├── incident_report.md
│   ├── SOP_log_incident.md
│   ├── run.py
│   ├── triage.sh               quick first look at a log file
│   ├── sql/                    load and investigation queries
│   └── output/                 result tables
└── p3_ai_support_agent/
    ├── requirements_and_uat.md
    ├── build_agent_db.py       builds the database the assistant reads
    ├── server.py               MCP server
    ├── run_uat.py              acceptance tests
    ├── validate_release.py     release checks
    └── UAT_results.csv, release_validation.csv
```

## Run it
```
pip install -r requirements.txt
python 00_get_data.py
python p1_delivery_rca/run.py
python p2_log_triage/run.py
bash p2_log_triage/triage.sh data/Hadoop_2k.log
python p3_ai_support_agent/build_agent_db.py
python p3_ai_support_agent/run_uat.py
python p3_ai_support_agent/validate_release.py
```
Run in this order: Project 3 uses the database that Projects 1 and 2 create.

**Tools:** SQL (DuckDB, BigQuery, Hive), HDFS, Python, Bash, Excel, MCP

**Data:** [Olist](https://github.com/olist/work-at-olist-data) (99,441 anonymised orders) and [LogHub](https://github.com/logpai/loghub) (four systems, 2,000 log lines each).

## How I used AI
I used Claude to write the code and draft the documents, and then edited the documents myself. I set up and ran all three projects, connected the assistant to Claude Desktop, checked its answer against the SQL results, and repeated the main query in BigQuery and Hive.
