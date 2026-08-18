#!/usr/bin/env bash

hyprctl switchxkblayout all next

layout=$(hyprctl devices -j | jq -r '
    .keyboards[]
    | select(.main == true)
    | .active_keymap
')

case "$layout" in
    "English (US)")
        title="Keyboard Layout"
        text="🇺🇸 English (US)"
        ;;
    German*)
        title="Keyboard Layout"
        text="🇩🇪 Deutsch (German)"
        ;;
    *)
        title="Keyboard Layout"
        text="$layout"
        ;;
esac

notify-send \
    -h string:x-canonical-private-synchronous:keyboard-layout \
    "$title" \
    "$text"
