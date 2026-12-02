#!/bin/bash
# analyse-logs.sh: simulate a CloudByte application log with severity levels.
# Author:  Gérard Treptow
# Created: 2026-12-02
# Purpose: Append COUNT synthetic timestamped lines to /logs/cloudbyte-app.log,
#          spread across the last 24 hours, for analyse-logs.sh to summarise.
# Usage:   sudo bash analyse-logs.sh

set -eo pipefail

# --- Sudo guard -----------------------------------------------------------
if [ "$EUID" -ne 0 ]; then
    echo "Error: log-generator.sh must be run as root (it writes to /logs)."
    echo "Hint: sudo bash $0"
    exit 1
fi

# --- Config ---------------------------------------------------------------
LOG=/logs/cloudbyte-app.log
OUTDIR=/logs/reports
REPORT="$OUTDIR/log-analysis-`date +%F_%H-%M-%S`.txt"

# --- Log section ----------------------------------------------------------
{
  echo "Source log: $LOG | Total entries: `wc -l < "$LOG"`"
  echo

  echo "=== Count by severity ==="
  awk '{ print $3 }' "$LOG" | sort | uniq -c | sort -rn
  echo

  echo "=== Busiest hour ==="
  awk '{ print $2 }' "$LOG" | cut -c1-2 | sort | uniq -c | sort -rn | head -1
  echo

  echo "=== CRITICAL entries ==="
  grep '\[CRITICAL\]' "$LOG" || echo '(none)'
} | tee "$REPORT"
