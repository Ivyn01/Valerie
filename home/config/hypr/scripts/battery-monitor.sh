#!/usr/bin/env bash

STATE_FILE="/tmp/valerie-battery-state"

last_state=""
[ -f "$STATE_FILE" ] && last_state=$(cat "$STATE_FILE")

while true; do
    battery=$(cat /sys/class/power_supply/BAT0/capacity)
    status=$(cat /sys/class/power_supply/BAT0/status)

    current="${status}-${battery}"

    if [ "$current" != "$last_state" ]; then

        case "$status" in
            Charging)
                notify-send \
                    -h string:x-canonical-private-synchronous:battery \
                    -h int:value:$battery \
                    "Charging" \
                    "${battery}%"
                ;;
            Discharging)

                case "$battery" in
                    20|10|5)

                        notify-send \
                            -u critical \
                            -h string:x-canonical-private-synchronous:battery \
                            -h int:value:$battery \
                            "Battery" \
                            "${battery}% remaining"
                        ;;
                esac
                ;;
            Full)

                notify-send \
                    -h string:x-canonical-private-synchronous:battery \
                    "Battery" \
                    "Fully charged"
                ;;
        esac

        echo "$current" > "$STATE_FILE"
        last_state="$current"

    fi

    sleep 60
done
