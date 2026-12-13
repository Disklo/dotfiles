#!/usr/bin/env bash

IMAGE="$(mktemp --suffix=.png /tmp/ocr_capture.XXXXXX)"

#PaddleOCR
#MODEL="$HOME/.local/share/models/paddleocr/PaddleOCR-VL-1.6-GGUF.gguf"
#MMPROJ="$HOME/.local/share/models/paddleocr/PaddleOCR-VL-1.6-GGUF-mmproj.gguf"

#Deepseek OCR 2
#MODEL="$HOME/.local/share/models/deepseek-ocr-2/deepseek-ocr-2-Q4_K_M.gguf"
#MMPROJ="$HOME/.local/share/models/deepseek-ocr-2/mmproj-deepseek-ocr-2-bf16.gguf"
#MMPROJ="$HOME/.local/share/models/deepseek-ocr-2/mmproj-deepseek-ocr-2-q8_0.gguf"

#Qwen3 VL 2B
MODEL="$HOME/.local/share/models/qwen3-vl-2b/Qwen3-VL-2B-Instruct-Q4_K_M.gguf"
MMPROJ="$HOME/.local/share/models/qwen3-vl-2b/mmproj-BF16.gguf"

#Gemma 4 E2B
#MODEL="$HOME/.local/share/models/gemma-4-e2b/gemma-4-E2B-it-Q4_K_M.gguf"
#MMPROJ="$HOME/.local/share/models/gemma-4-e2b/mmproj-BF16.gguf"

#Gemma 4 E2B QAT
#MODEL="$HOME/.local/share/models/gemma-4-e2b-qat/gemma-4-E2B-it-qat-UD-Q2_K_XL.gguf"
#MMPROJ="$HOME/.local/share/models/gemma-4-e2b-qat/mmproj-BF16.gguf"

#Qwen 3.5 4B Instruct
#MODEL="$HOME/.local/share/models/qwen-3.5-4b-instruct/Qwen3-VL-4B-Instruct-Q4_K_M.gguf"
#MMPROJ="$HOME/.local/share/models/qwen-3.5-4b-instruct/mmproj-BF16.gguf"

#Qwen3 VL 4B
#MODEL="$HOME/.local/share/models/qwen3-vl-4b/Qwen3-VL-4B-Instruct-Q4_K_M.gguf"
#MMPROJ="$HOME/.local/share/models/qwen3-vl-4b/mmproj-BF16.gguf"

RAW_FILE="$(mktemp /tmp/ocr_raw_output.XXXXXX)"
DEBUG="$(mktemp --suffix=.log /tmp/ocr_debug.XXXXXX)"

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" >> "$DEBUG"
}
echo "[$(date '+%Y-%m-%d %H:%M:%S')] New OCR Session Started" > "$DEBUG"

if [ ! -f "$MODEL" ] || [ ! -f "$MMPROJ" ]; then
    log "ERROR: Model or mmproj file missing at specified paths"
    notify-send -u critical "OCR Failed" "Model files not found"
    exit 1
fi

rm -f "$IMAGE" "$RAW_FILE"

log "Capturing image..."
if [ -n "$HYPRLAND_INSTANCE_SIGNATURE" ] && command -v hyprshot >/dev/null 2>&1; then
    hyprshot -m region --freeze -s -o "$(dirname "$IMAGE")" -f "$(basename "$IMAGE")"
    killall -q hyprpicker
else
    grim -g "$(slurp)" "$IMAGE"
fi
if [ ! -s "$IMAGE" ]; then
    log "WARNING: No image captured"
    exit 0
fi

if [ ! -f "$IMAGE" ]; then
    log "WARNING: No image captured"
    exit 0
fi

IMAGE_SIZE=$(stat -c%s "$IMAGE" 2>/dev/null || wc -c < "$IMAGE")
log "Image captured successfully. Size: $IMAGE_SIZE bytes."

IMG_W=$(identify -format "%w" "$IMAGE" 2>/dev/null)
IMG_H=$(identify -format "%h" "$IMAGE" 2>/dev/null)

if [ -z "$IMG_W" ] || [ -z "$IMG_H" ]; then
    DIMENSIONS=$(file "$IMAGE" | grep -E -o '[0-9]+ x [0-9]+' | head -1)
    IMG_W=$(echo "$DIMENSIONS" | awk '{print $1}')
    IMG_H=$(echo "$DIMENSIONS" | awk '{print $3}')
fi

if [ -n "$IMG_W" ] && [ -n "$IMG_H" ]; then
    if [ "$IMG_W" -le 10 ] && [ "$IMG_H" -le 10 ]; then
        log "WARNING: Image dimensions (${IMG_W}x${IMG_H}) are 10x10 or smaller. Cancelling"
        notify-send -t 2000 "OCR Cancelled" "The selected area is too small"
        rm -f "$IMAGE"
        exit 0
    fi
fi

notify-send -t 2000 "OCR" "Processing image..."

log "Starting llama-cli..."
START_TIME=$(date +%s)

# script wrapper: llama-cli outputs nothing when stdout is redirected without a PTY
# -st: single turn, exits instead of hanging in interactive mode
script -q -c "llama-cli \
  -m '$MODEL' \
  --mmproj '$MMPROJ' \
  -ngl 99 \
  --image '$IMAGE' \
  -c 4096 \
  --temp 0.2 \
  --top-k 10 \
  -n 4096 \
  -st \
  --no-display-prompt \
  -p '<image>Transcribe all text from this image exactly as written. If handwriting is messy or ambiguous, use surrounding linguistic context to infer the correct words. Output only the transcribed text.'" /dev/null > "$RAW_FILE" 2>>"$DEBUG"

LLAMA_EXIT=$?
END_TIME=$(date +%s)

log "llama-cli completed in $((END_TIME - START_TIME)) seconds. (Exit code: $LLAMA_EXIT)"

if [ ! -f "$RAW_FILE" ]; then
    log "ERROR: Raw output file was not created"
    notify-send -u critical "OCR Failed" "Llama-cli failed to produce output"
    exit 1
fi

RAW_SIZE=$(wc -c < "$RAW_FILE")
log "Raw output size: $RAW_SIZE bytes."

# strip ANSI codes and CRs from script output
TEXT=$(cat "$RAW_FILE" | tr -d '\r' | sed $'s/\033\\[[0-9;]*[a-zA-Z]//g')

# strips prompt/logo header, think blocks, timing stats lines, trailing prompts and empty lines
TEXT=$(echo "$TEXT" \
    | sed "1,/.*<image>.*$/d" \
    | sed -e '/<think>/,/<\/think>/d' -e 's/<think>.*<\/think>//g' \
    | sed -e '/\[Start thinking\]/,/\[End thinking\]/d' -e 's/\[Start thinking\].*\[End thinking\]//g' \
    | sed -e '/^\[.*t\/s.*\]/d' -e '/^\[.*llama_/d' -e '/^\[.*ggml_/d' \
    | sed -e '/^>[[:space:]]*$/d' -e '/^Exiting\.\.\.$/d' \
    | sed '/^$/d')

log "Final TEXT length: ${#TEXT} characters"
log "Final TEXT preview: $(echo "$TEXT" | head -c 100 | tr '\n' ' ')"

if [ -n "${TEXT//[$'\n\r\t ']}" ]; then
    printf "%s" "$TEXT" | wl-copy
    PREVIEW=$(echo "$TEXT" | head -1)
    [ ${#PREVIEW} -gt 100 ] && PREVIEW="${PREVIEW:0:100}..."
    notify-send "OCR Complete" "$PREVIEW"
    log "SUCCESS: OCR complete, text copied to clipboard."
else
    notify-send -u critical "OCR Failed" "No text detected"
    log "FAIL: No text detected by llama-cli"
fi

rm -f "$IMAGE" "$RAW_FILE"
log "Cleanup complete. Session ended."
