#!/bin/sh

last=$(wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null | awk '{print $2}')

while true; do
    pactl subscribe 2>/dev/null | while IFS= read -r line; do
        case "$line" in
            "Event 'change' on sink "*) ;;
            *) continue ;;
        esac
        vol=$(wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null | awk '{print $2}')
        [ -n "$vol" ] || continue
        if [ "$(pactl get-sink-mute @DEFAULT_SINK@ 2>/dev/null)" = "Mute: yes" ] && [ -n "$last" ] && [ "$vol" != "$last" ]; then
            awk -v v="$vol" 'BEGIN { exit !(v > 0) }' && wpctl set-mute @DEFAULT_AUDIO_SINK@ 0
        fi
        last=$vol
    done
    sleep 1
done
