#!/usr/bin/env bash
#
# log_analyzer.sh — summarise a web access log with a pipe chain.
#
# Shows how small tools (awk, sort, uniq, head, grep) combine through pipes.
#
# Usage:
#   ./log_analyzer.sh <access.log>
#
set -euo pipefail

LOG="${1:-}"

if [[ -z "$LOG" || ! -r "$LOG" ]]; then
    echo "Usage: $0 <readable-access-log>" >&2
    exit 1
fi

echo "File: $LOG  ($(wc -l < "$LOG") requests)"
echo
echo "Top 5 client IPs:"
awk '{print $1}' "$LOG" | sort | uniq -c | sort -rn | head -5
echo
echo "Requests per HTTP status code:"
awk '{print $9}' "$LOG" | sort | uniq -c | sort -rn
echo
echo "Most requested paths:"
awk '{print $7}' "$LOG" | sort | uniq -c | sort -rn | head -5
echo
echo "Error lines (4xx/5xx):"
awk '$9 >= 400' "$LOG" | wc -l
