#!/bin/bash

# Usage: ./app_health_check.sh <application-url>

URL="${1:-http://127.0.0.1:4499}"
TIMEOUT=5
LOG_FILE="./app_health.log"

echo "======================================"
echo "       APPLICATION HEALTH CHECK"
echo "======================================"

echo "Checking URL: $URL"

# Check whether curl is installed
if ! command -v curl >/dev/null 2>&1; then
    echo "ERROR: curl is not installed."
    echo "Install it using: sudo apt install curl"
    exit 2
fi

# Send HTTP request and capture status code
HTTP_CODE=$(curl -sS -o /dev/null \
    -w "%{http_code}" \
    --max-time "$TIMEOUT" \
    "$URL" 2>/dev/null)

TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')

# Evaluate HTTP response
if [[ "$HTTP_CODE" =~ ^2[0-9][0-9]$ ]]; then
    STATUS="UP"
    MESSAGE="SUCCESS: Application is UP. HTTP Status: $HTTP_CODE"
    EXIT_CODE=0
else
    STATUS="DOWN"
    MESSAGE="ALERT: Application is DOWN. HTTP Status: ${HTTP_CODE:-000}"
    EXIT_CODE=1
fi

echo "$MESSAGE"

# Save result to log file
echo "[$TIMESTAMP] $URL - $STATUS - HTTP $HTTP_CODE" >> "$LOG_FILE"

echo "Log file: $LOG_FILE"

exit "$EXIT_CODE"
