#!/usr/bin/env bash
# First-look triage of a log file with standard Linux tools.
# Works for the Hadoop log layout: date time,ms LEVEL [thread] component: message
# Usage (from the main folder):  bash p2_log_triage/triage.sh data/Hadoop_2k.log
set -euo pipefail
LOG="${1:?Give me a log file, e.g. data/Hadoop_2k.log}"

echo "== File: $LOG ($(wc -l < "$LOG") lines)"
echo; echo "== Lines per severity"
# Use the severity COLUMN ($3), not a word search: "ERROR ... ERROR IN CONTACTING RM" would count twice.
awk '$3 ~ /^(INFO|WARN|ERROR|FATAL)$/ {print $3}' "$LOG" | sort | uniq -c | sort -rn

echo; echo "== WARN/ERROR/FATAL lines per minute "
awk '$0 ~ / (WARN|ERROR|FATAL) / {print $1, substr($2,1,5)}' "$LOG" | sort | uniq -c

echo; echo "== First ERROR and first FATAL"
grep -m1 ' ERROR ' "$LOG" | cut -c1-220 || true
grep -m1 ' FATAL ' "$LOG" | cut -c1-330 || true

echo; echo "== Most repeated problem messages (numbers replaced by N so repeats group together)"
grep -E ' (WARN|ERROR|FATAL) ' "$LOG" | sed -E 's/^[^]]*\] //; s/[0-9]+/N/g' | cut -c1-120 | sort | uniq -c | sort -rn | head -8 || true
