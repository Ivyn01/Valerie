#!/usr/bin/env bash

case "$1" in
    up)
        wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+
        ;;
    down)
        wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-
        ;;
    mute)
        wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle
        ;;
esac

volume=$(wpctl get-volume @DEFAULT_AUDIO_SINK@ | awk '{print int($2*100)}')

if wpctl get-volume @DEFAULT_AUDIO_SINK@ | grep -q MUTED; then
    icon="audio-volume-muted-symbolic"
    text="Muted"
else
    if [ "$volume" -lt 35 ]; then
        icon="audio-volume-low-symbolic"
    elif [ "$volume" -lt 70 ]; then
        icon="audio-volume-medium-symbolic"
    else
        icon="audio-volume-high-symbolic"
    fi

    text="${volume}%"
fi

notify-send \
    -h string:x-canonical-private-synchronous:volume \
    -h int:value:$volume \
    "Volume" \
    "$text"
