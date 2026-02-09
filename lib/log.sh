#!/bin/bash
# NetPulse - Logging utilities

NETPULSE_LOG_DIR="${NETPULSE_LOG_DIR:-/var/log/netpulse}"

np_log_init() {
    local component="$1"
    export NP_LOG_FILE="${NETPULSE_LOG_DIR}/${component}.log"
    mkdir -p "$NETPULSE_LOG_DIR"
}

np_log() {
    local msg="$1"
    local max_lines="${NP_LOGGING_MAX_LINES:-1000}"
    local keep_lines="${NP_LOGGING_KEEP_LINES:-200}"

    echo "$(date '+%Y-%m-%d %H:%M:%S') $msg" >> "$NP_LOG_FILE"

    # Auto-rotate
    local lines
    lines=$(wc -l < "$NP_LOG_FILE" 2>/dev/null || echo 0)
    if [ "$lines" -gt "$max_lines" ]; then
        tail -n "$keep_lines" "$NP_LOG_FILE" > "${NP_LOG_FILE}.tmp" && \
            mv "${NP_LOG_FILE}.tmp" "$NP_LOG_FILE"
    fi
}
