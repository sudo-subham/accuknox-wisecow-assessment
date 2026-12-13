#!/bin/bash

# Thresholds (percentage or process count)
CPU_THRESHOLD=80
MEMORY_THRESHOLD=80
DISK_THRESHOLD=80
PROCESS_THRESHOLD=300

LOG_FILE="./system_health.log"

# Get CPU statistics
read_cpu_stats() {
    read -r cpu user nice system idle iowait irq softirq steal rest < /proc/stat
    TOTAL=$((user + nice + system + idle + iowait + irq + softirq + steal))
    IDLE=$((idle + iowait))
    echo "$TOTAL $IDLE"
}

echo "======================================"
echo "       SYSTEM HEALTH MONITOR"
echo "======================================"

# CPU usage calculation
read -r TOTAL1 IDLE1 <<< "$(read_cpu_stats)"
sleep 1
read -r TOTAL2 IDLE2 <<< "$(read_cpu_stats)"

CPU_USAGE=$(awk -v t1="$TOTAL1" -v t2="$TOTAL2" \
    -v i1="$IDLE1" -v i2="$IDLE2" \
    'BEGIN {
        total=t2-t1
        if (total <= 0) print 0
        else printf "%.0f", (total-(i2-i1))*100/total
    }')

# Memory usage calculation
MEMORY_USAGE=$(free | awk '/^Mem:/ {
    if ($2 > 0) printf "%.0f", ($3/$2)*100
    else print 0
}')

# Root disk usage
DISK_USAGE=$(df -P / | awk 'NR==2 {
    gsub("%","",$5)
    print $5
}')

# Running process count
PROCESS_COUNT=$(ps -e --no-headers | wc -l)

echo "CPU Usage       : ${CPU_USAGE}%"
echo "Memory Usage    : ${MEMORY_USAGE}%"
echo "Disk Usage      : ${DISK_USAGE}%"
echo "Running Processes: ${PROCESS_COUNT}"

# Check thresholds and log alerts
ALERT=0

check_threshold() {
    local name="$1"
    local value="$2"
    local threshold="$3"

    if (( value > threshold )); then
        MESSAGE="ALERT: $name is ${value}, exceeding threshold ${threshold}"
        echo "$MESSAGE"
        echo "$(date '+%Y-%m-%d %H:%M:%S') $MESSAGE" >> "$LOG_FILE"
        ALERT=1
    else
        echo "OK: $name is within the threshold."
    fi
}

check_threshold "CPU Usage" "$CPU_USAGE" "$CPU_THRESHOLD"
check_threshold "Memory Usage" "$MEMORY_USAGE" "$MEMORY_THRESHOLD"
check_threshold "Disk Usage" "$DISK_USAGE" "$DISK_THRESHOLD"
check_threshold "Running Processes" "$PROCESS_COUNT" "$PROCESS_THRESHOLD"

if (( ALERT == 1 )); then
    echo "System Health: WARNING"
else
    echo "System Health: HEALTHY"
fi

echo "Log file: $LOG_FILE"
