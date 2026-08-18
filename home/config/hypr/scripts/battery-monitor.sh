#!/usr/bin/env bash

BATTERY="/sys/class/power_supply/BAT0"
AC="/sys/class/power_supply/ADP0/online"

LOW_THRESHOLD=30
CRITICAL_THRESHOLD=20
EMERGENCY_THRESHOLD=10
CHARGE_LIMIT=80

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

battery="$(read_battery)"
status="$(read_status)"
ac="$(read_ac)"

last_battery="$battery"
last_status="$status"
last_ac="$ac"

while true; do
    sleep 5

    battery="$(read_battery)"
    status="$(read_status)"
    ac="$(read_ac)"

    # Charger connected
    if [[ "$last_ac" == "0" && "$ac" == "1" ]]; then
        if (( battery >= CHARGE_LIMIT )); then
            notify normal \
                "🔋 Charge limit reached" \
                "Battery: ${battery}% • Limit: ${CHARGE_LIMIT}%"
        else
            notify normal \
                "🔌 Charger connected" \
                "Battery: ${battery}% • Charging to ${CHARGE_LIMIT}%"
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
       (( last_battery < CHARGE_LIMIT && battery >= CHARGE_LIMIT )); then
        notify normal \
            "🔋 Charge limit reached" \
            "Battery: ${battery}% • Charging stopped at ${CHARGE_LIMIT}%"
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
