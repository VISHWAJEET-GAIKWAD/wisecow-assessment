#!/usr/bin/env bash
set -euo pipefail

CPU_THRESHOLD=80
MEM_THRESHOLD=80
DISK_THRESHOLD=80
PROC_THRESHOLD=300
LOG_FILE="${1:-./system_health.log}"

timestamp() {
    date "+%Y-%m-%d %H:%M:%S"
}

log_alert() {
    echo "[$(timestamp)] ALERT: $1" | tee -a "$LOG_FILE"
}

log_info() {
    echo "[$(timestamp)] OK: $1" | tee -a "$LOG_FILE"
}

CPU_USAGE=$(top -bn1 | grep "Cpu(s)" | awk '{print int(100 - $8)}')
MEM_USAGE=$(free | awk '/Mem:/ {printf("%d", $3/$2 * 100)}')
DISK_USAGE=$(df -h / | awk 'NR==2 {gsub("%",""); print $5}')
PROC_COUNT=$(ps -e --no-headers | wc -l)

echo "----------------------------------------" | tee -a "$LOG_FILE"
echo "[$(timestamp)] System Health Check" | tee -a "$LOG_FILE"

if [ "$CPU_USAGE" -gt "$CPU_THRESHOLD" ]; then
    log_alert "High CPU usage: ${CPU_USAGE}% (threshold: ${CPU_THRESHOLD}%)"
else
    log_info "CPU usage: ${CPU_USAGE}%"
fi

if [ "$MEM_USAGE" -gt "$MEM_THRESHOLD" ]; then
    log_alert "High Memory usage: ${MEM_USAGE}% (threshold: ${MEM_THRESHOLD}%)"
else
    log_info "Memory usage: ${MEM_USAGE}%"
fi

if [ "$DISK_USAGE" -gt "$DISK_THRESHOLD" ]; then
    log_alert "High Disk usage on /: ${DISK_USAGE}% (threshold: ${DISK_THRESHOLD}%)"
else
    log_info "Disk usage on /: ${DISK_USAGE}%"
fi

if [ "$PROC_COUNT" -gt "$PROC_THRESHOLD" ]; then
    log_alert "High Process count: ${PROC_COUNT} (threshold: ${PROC_THRESHOLD})"
else
    log_info "Running processes: ${PROC_COUNT}"
fi
