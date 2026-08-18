#!/usr/bin/env bash

set -u

interface=$(
    nmcli -t -f DEVICE,TYPE,STATE device |
        awk -F: '$2 == "wifi" && $3 != "unavailable" {print $1; exit}'
)

[ -z "$interface" ] && exit 1


get_networks() {
    local rescan="$1"

    nmcli -t \
        -f IN-USE,SSID \
        device wifi list \
        --rescan "$rescan" \
        ifname "$interface" |
        awk -F: '
            {
                inuse = $1
                ssid = $2

                if (ssid == "")
                    ssid = "<Hidden network>"

                if (!(ssid in seen)) {
                    seen[ssid] = 1

                    printf "%s\t%s\n",
                        (inuse == "*" ? "yes" : "no"),
                        ssid
                }
            }
        '
}

build_menu() {
    local -n networks_ref=$1

    display_list=(
        "↻  Scan for networks"
    )

    entry_type=(
        "scan"
    )

    entry_ssid=(
        ""
    )

    for network in "${networks_ref[@]}"; do
	IFS=$'\t' read -r connected ssid <<< "$network"

	if [ "$connected" = "yes" ]; then
	    display_list+=("●  $ssid    Disconnect")
	    entry_type+=("disconnect")
	else
	    display_list+=("   $ssid")
	    entry_type+=("network")
	fi


        entry_ssid+=("$ssid")
    done
}


# Initial menu = cached list.
mapfile -t networks < <(get_networks no)

while true; do

    build_menu networks

    selection=$(
        printf '%s\n' "${display_list[@]}" |
            walker --dmenu --index --placeholder "Wi-Fi"
    )

    [ -z "$selection" ] && exit 0

    case "${entry_type[$selection]}" in

        scan)
            notify-send \
                -t 1500 \
                -h string:x-canonical-private-synchronous:wifi \
                "Wi-Fi" \
                "Scanning for networks…"

            # IMPORTANT:
            # Store the freshly scanned results and use THESE results
            # directly in the next Walker invocation.
            mapfile -t networks < <(get_networks yes)

            continue
            ;;

        disconnect)
            if nmcli device disconnect "$interface" >/dev/null 2>&1; then
                notify-send \
                    -h string:x-canonical-private-synchronous:wifi \
                    "Wi-Fi" \
                    "Disconnected"
            else
                notify-send \
                    -u critical \
                    -h string:x-canonical-private-synchronous:wifi \
                    "Wi-Fi" \
                    "Failed to disconnect"
            fi

            exit 0
            ;;

        network)
            ssid="${entry_ssid[$selection]}"

            [ "$ssid" = "<Hidden network>" ] && exit 0

            # Existing saved connection.
            if nmcli -t -f NAME connection show |
                grep -Fxq "$ssid"; then

                if nmcli connection up id "$ssid" >/dev/null 2>&1; then
                    notify-send \
                        -h string:x-canonical-private-synchronous:wifi \
                        "Wi-Fi" \
                        "Connected to $ssid"
                else
                    notify-send \
                        -u critical \
                        -h string:x-canonical-private-synchronous:wifi \
                        "Wi-Fi" \
                        "Failed to connect to $ssid"
                fi

                exit 0
            fi

            # New secured network.
            password=$(
                walker --dmenu \
                    --password \
                    --placeholder "Password for $ssid"
            )

            [ -z "$password" ] && exit 0

            if nmcli device wifi connect "$ssid" \
                password "$password" \
                ifname "$interface" \
                >/dev/null 2>&1; then

                notify-send \
                    -h string:x-canonical-private-synchronous:wifi \
                    "Wi-Fi" \
                    "Connected to $ssid"
            else
                notify-send \
                    -u critical \
                    -h string:x-canonical-private-synchronous:wifi \
                    "Wi-Fi" \
                    "Failed to connect to $ssid"
            fi

            exit 0
            ;;
    esac
done
