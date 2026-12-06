#!/bin/bash
# Takes screenshots of every screen with headless Chrome.
# Usage: tools/screenshots.sh <prefix> [port]   (serves build/web, saves to docs/screens)
# Build first:  flutter build web --dart-define=SHOTS=true   (SHOTS enables ?demo=1 style test links)
PREFIX=${1:-after}; PORT=${2:-8765}
CH="/c/Program Files/Google/Chrome/Application/chrome.exe"
OUT="$(cd "$(dirname "$0")/.." && pwd)/docs/screens"; mkdir -p "$OUT"
shot() { # name route width height
  "$CH" --headless=new --disable-gpu --hide-scrollbars --window-size=$3,$4 \
    --virtual-time-budget=40000 --run-all-compositor-stages-before-draw \
    --screenshot="$OUT/${PREFIX}_$1.png" "http://localhost:$PORT/#$2" >/dev/null 2>&1
}
SCREENS="${SCREENS_FILE:-$(dirname "$0")/screens.txt}"
while IFS='|' read -r name route w h; do
  [ -z "$name" ] && continue
  shot "$name" "$route" "$w" "$h"
done < "$SCREENS"
