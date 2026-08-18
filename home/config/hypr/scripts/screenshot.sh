#!/usr/bin/env bash

DIR="$HOME/Pictures/Screenshots"

mkdir -p "$DIR"

hyprshot --silent -m region -o "$DIR"

latest=$(ls -t "$DIR" | head -n1)

[ -z "$latest" ] && exit

wl-copy < "$DIR/$latest"

notify-send \
    -h string:x-canonical-private-synchronous:screenshot \
    "Screenshot" \
    "Saved and copied to clipboard"
