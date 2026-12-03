#!/usr/bin/env bash
#
# system_report.sh — print a quick health report (uptime, memory, disk, top processes)
# and optionally save it to a file.
#
# Usage:
#   ./system_report.sh                 # print to screen
#   ./system_report.sh report.txt      # print and save a copy
#
set -uo pipefail

OUTPUT_FILE="${1:-}"
DISK_WARN=80          # warn when a filesystem is at or above this % used

report() {
    echo "===== System report: $(hostname) — $(date '+%Y-%m-%d %H:%M') ====="
    echo
    echo "--- Uptime & load ---"
    uptime
    echo
    echo "--- Memory (MB) ---"
    free -m
    echo
    echo "--- Disk usage ---"
    df -h -x tmpfs -x devtmpfs -x efivarfs -x fuse.rclone 2>/dev/null
    echo
    # Loop over df output and flag busy filesystems (awk strips the % sign).
    df -P -x tmpfs -x devtmpfs -x efivarfs -x fuse.rclone 2>/dev/null | awk 'NR>1 {gsub("%","",$5); print $5, $6}' |
    while read -r used mount; do
        if (( used >= DISK_WARN )); then
            echo "WARNING: $mount is ${used}% full"
        fi
    done
    echo
    echo "--- Top 5 processes by memory ---"
    ps -eo pid,user,%cpu,%mem,comm --sort=-%mem | head -n 6
}

if [[ -n "$OUTPUT_FILE" ]]; then
    report | tee "$OUTPUT_FILE"      # tee = show on screen and write to file
    echo
    echo "Saved to $OUTPUT_FILE"
else
    report
fi
