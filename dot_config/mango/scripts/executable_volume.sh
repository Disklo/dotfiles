#!/bin/sh

case "$1" in
    up)   wpctl set-volume @DEFAULT_AUDIO_SINK@ 0.062992+
          wpctl set-mute @DEFAULT_AUDIO_SINK@ 0 ;;
    down) wpctl set-volume @DEFAULT_AUDIO_SINK@ 0.062992- ;;
    mute) amixer sset Master toggle >/dev/null ;;
    *) exit 1 ;;
esac

vol=$(wpctl get-volume @DEFAULT_AUDIO_SINK@ | awk '{printf "%g", $2 * 100}')

if awk -v v="$vol" 'BEGIN { exit !(v > 100) }'; then
    wpctl set-volume @DEFAULT_AUDIO_SINK@ 1.0
    vol=100
fi

if [ "$1" = down ] && [ "$vol" = 0 ]; then
    wpctl set-mute @DEFAULT_AUDIO_SINK@ 0
fi

amixer get Master | grep -q '\[off\]' && vol=0

echo "$vol" > /tmp/wob.fifo
