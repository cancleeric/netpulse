#!/bin/bash
# NetPulse - Configuration loader
# Parses INI-style config into shell variables with NP_ prefix

NETPULSE_CONF="${NETPULSE_CONF:-/etc/netpulse/netpulse.conf}"

load_config() {
    if [ ! -f "$NETPULSE_CONF" ]; then
        echo "ERROR: Config file not found: $NETPULSE_CONF" >&2
        echo "Copy the example: sudo cp /etc/netpulse/netpulse.conf.example /etc/netpulse/netpulse.conf" >&2
        exit 1
    fi

    # Check permissions — config should not be world-readable
    local perms
    perms=$(stat -c '%a' "$NETPULSE_CONF" 2>/dev/null)
    if [[ "$perms" =~ [0-9]*[4-7]$ ]] && [ "$(stat -c '%U' "$NETPULSE_CONF")" != "root" ]; then
        echo "WARNING: $NETPULSE_CONF is world-readable. Run: sudo chmod 600 $NETPULSE_CONF" >&2
    fi

    local section=""
    while IFS= read -r line || [ -n "$line" ]; do
        # Strip comments and whitespace
        line="${line%%#*}"
        line="$(echo "$line" | xargs 2>/dev/null)"
        [ -z "$line" ] && continue

        # Section header
        if [[ "$line" =~ ^\[([a-zA-Z_]+)\]$ ]]; then
            section="${BASH_REMATCH[1]}"
            continue
        fi

        # Key = value
        if [[ "$line" =~ ^([a-zA-Z_]+)[[:space:]]*=[[:space:]]*(.*)$ ]]; then
            local key="${BASH_REMATCH[1]}"
            local val="${BASH_REMATCH[2]}"
            # Export as NP_SECTION_KEY
            local varname="NP_${section^^}_${key^^}"
            export "$varname"="$val"
        fi
    done < "$NETPULSE_CONF"
}

# Convenience: get config value with default
np_get() {
    local varname="NP_${1^^}_${2^^}"
    echo "${!varname:-$3}"
}
