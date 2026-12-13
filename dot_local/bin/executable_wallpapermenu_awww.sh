#!/bin/bash

WALLPAPER_DIR="$HOME/.local/share/backgrounds"

if [[ ! -d "$WALLPAPER_DIR" ]]; then
    notify-send "Error" "Wallpaper directory not found: $WALLPAPER_DIR"
    exit 1
fi

mapfile -t wallpapers < <(find "$WALLPAPER_DIR" -type f \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" -o -iname "*.webp" \) -printf "%f\n" | sort)

if [[ ${#wallpapers[@]} -eq 0 ]]; then
    notify-send "Error" "No wallpapers found in $WALLPAPER_DIR"
    exit 1
fi

if command -v imagepicker >/dev/null 2>&1; then
    WALLPAPER_PATH=$(imagepicker "$WALLPAPER_DIR")
    if [[ -z "$WALLPAPER_PATH" ]]; then
        exit 0
    fi
else
    if ! command -v fuzzel >/dev/null 2>&1; then
        notify-send "Error" "Neither imagepicker nor fuzzel found."
        exit 1
    fi
    selected=$(printf '%s\n' "${wallpapers[@]}" | fuzzel --dmenu --prompt "Select Wallpaper: ")
    if [[ -z "$selected" ]]; then
        exit 0
    fi
    WALLPAPER_PATH="$WALLPAPER_DIR/$selected"
fi

if command -v swww &> /dev/null; then
    SWWW_CMD="swww"
elif command -v awww &> /dev/null; then
    SWWW_CMD="awww"
else
    notify-send "Error" "Neither swww nor awww found."
    exit 1
fi

if [[ "$SWWW_CMD" == "awww" ]]; then
    if ! $SWWW_CMD query &> /dev/null; then
        nohup awww-daemon >/dev/null 2>&1 &
        disown
        for _ in $(seq 1 20); do
            $SWWW_CMD query &> /dev/null && break
            sleep 0.25
        done
    fi
else
    if ! $SWWW_CMD query &> /dev/null; then
        $SWWW_CMD init &
        sleep 0.5
    fi
fi

if ! $SWWW_CMD query &> /dev/null; then
    notify-send "Error" "Wallpaper daemon ($SWWW_CMD) failed to start."
    exit 1
fi

$SWWW_CMD img "$WALLPAPER_PATH" --transition-type simple --transition-fps 144 --transition-duration 0.7 --transition-step 9
