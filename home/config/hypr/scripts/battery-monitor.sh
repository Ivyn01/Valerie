#!/usr/bin/env bash

BATTERY="/sys/class/power_supply/BAT0"
AC="/sys/class/power_supply/ADP0/online"

LOW_THRESHOLD=30
CRITICAL_THRESHOLD=20
EMERGENCY_THRESHOLD=10
CHARGE_LIMIT_FILE="/sys/class/power_supply/BAT0/charge_control_end_threshold"

read_battery() {
    cat "$BATTERY/capacity"
}

read_status() {
    cat "$BATTERY/status"
}

read_ac() {
    cat "$AC"
}

notify() {
    local urgency="$1"
    local title="$2"
    local body="$3"

    notify-send \
        -u "$urgency" \
        -h string:x-canonical-private-synchronous:battery \
        "$title" \
        "$body"
}

read_charge_limit() {
    local limit

    if [[ -r "$CHARGE_LIMIT_FILE" ]]; then
        limit="$(<"$CHARGE_LIMIT_FILE")"

        if [[ "$limit" =~ ^[0-9]+$ ]] && (( limit >= 20 && limit <= 100 )); then
            printf '%s\n' "$limit"
            return
        fi
    fi

    # Safe fallback if the kernel interface temporarily isn't available.
    printf '80\n'
}

battery="$(read_battery)"
status="$(read_status)"
ac="$(read_ac)"

last_battery="$battery"
last_status="$status"
last_ac="$ac"

while true; do
    sleep 3

    battery="$(read_battery)"
    status="$(read_status)"
    ac="$(read_ac)"
    charge_limit="$(read_charge_limit)"

    # Charger connected
    if [[ "$last_ac" == "0" && "$ac" == "1" ]]; then
        if (( battery >= charge_limit )); then
            notify normal \
                "🔋 Charge limit reached" \
                "Battery: ${battery}% • Limit: ${charge_limit}%"
        else
            notify normal \
                "🔌 Charger connected" \
                "Battery: ${battery}% • Charging to ${charge_limit}%"
        fi
    fi

    # Charger disconnected
    if [[ "$last_ac" == "1" && "$ac" == "0" ]]; then
        notify normal \
            "🔌 Charger disconnected" \
            "Battery: ${battery}%"
    fi

    # Reached charge limit while charging.
    # Detect crossing the limit rather than notifying every percentage.
    if [[ "$status" == "Charging" ]] &&
       (( last_battery < charge_limit && battery >= charge_limit )); then
        notify normal \
            "🔋 Charge limit reached" \
            "Battery: ${battery}% • Charging stopped at ${charge_limit}%"
    fi

    # Low-battery threshold: notify when crossing downward through 30%.
    if [[ "$status" == "Discharging" ]] &&
       (( last_battery > LOW_THRESHOLD && battery <= LOW_THRESHOLD )); then
        notify normal \
            "🟡 Battery low" \
            "Battery: ${battery}% • Consider connecting the charger"
    fi

    # Critical threshold: 20%.
    if [[ "$status" == "Discharging" ]] &&
       (( last_battery > CRITICAL_THRESHOLD && battery <= CRITICAL_THRESHOLD )); then
        notify critical \
            "⚠️ Battery critical" \
            "Battery: ${battery}% remaining"
    fi

    # Emergency threshold: 10%.
    if [[ "$status" == "Discharging" ]] &&
       (( last_battery > EMERGENCY_THRESHOLD && battery <= EMERGENCY_THRESHOLD )); then
        notify critical \
            "🚨 Battery very low" \
            "Battery: ${battery}% remaining"
    fi

    last_battery="$battery"
    last_status="$status"
    last_ac="$ac"
done
