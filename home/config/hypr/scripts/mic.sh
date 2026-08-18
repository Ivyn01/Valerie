#!/usr/bin/env bash

wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle

if wpctl get-volume @DEFAULT_AUDIO_SOURCE@ | grep -q MUTED; then
    notify-send \
        -h string:x-canonical-private-synchronous:microphone \
        "Microphone" \
        "Muted"
else
    notify-send \
        -h string:x-canonical-private-synchronous:microphone \
        "Microphone" \
        "On"
fi
