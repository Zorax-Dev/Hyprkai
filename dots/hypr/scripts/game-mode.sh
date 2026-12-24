#!/bin/bash

STATE_FILE="${XDG_RUNTIME_DIR:?}/hypr_game_mode"

if [ ! -f "$STATE_FILE" ]; then
    # ---------- Enable Game Mode ----------
    hyprctl eval 'hl.config({
        animations = { enabled = false },
        decoration = { blur = { enabled = false }, shadow = { enabled = false }, rounding = 0 },
        general = { border_size = 0, gaps_in = 1, gaps_out = 1 }
    })' || exit 1

    pkill swaync
    pkill cava

    powerprofilesctl set performance

    touch "$STATE_FILE"
    notify-send "🎮 Game Mode" "Enabled"

else
    # ---------- Restore Normal Mode ----------
    hyprctl reload

    swaync &

    powerprofilesctl set balanced

    rm "$STATE_FILE"
    notify-send "✨ Normal Mode" "Restored"
fi
