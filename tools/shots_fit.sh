#!/bin/bash
# Rebuilds the SHOTS web app, serves it and screenshots the fit-check screens. Usage: tools/shots_fit.sh <prefix>
cd "$(dirname "$0")/.."
flutter build web --dart-define=SHOTS=true 2>&1 | tail -1
(python -m http.server 8765 --directory build/web >/dev/null 2>&1 &)
sleep 2
SCREENS_FILE=tools/screens_fit.txt bash tools/screenshots.sh "${1:-fit}" 8765
pkill -f "http.server 8765" 2>/dev/null
