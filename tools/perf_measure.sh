#!/bin/bash
# Measures first-frame time and frame times in real time with headless Chrome.
# Build first:  flutter build web --release --dart-define=PERF=true --dart-define=SHOTS=true -o build/perf_x
# Usage: tools/perf_measure.sh build/perf_x [port] [width] [height]
DIR=${1:?build dir}; PORT=${2:-8790}; W=${3:-1000}; H=${4:-900}
CH="/c/Program Files/Google/Chrome/Application/chrome.exe"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
python -m http.server $PORT --directory "$ROOT/$DIR" >/dev/null 2>&1 &
SRV=$!
sleep 1
ROUTE_LIST=("/?demo=1" "/game?word=iring" "/progress?demo=1"); [ -n "$ONLY" ] && ROUTE_LIST=("$ONLY")
for r in "${ROUTE_LIST[@]}"; do
  echo "== $r  (${W}x${H})"
  timeout 26 "$CH" --headless=new --window-size=$W,$H --enable-logging=stderr --v=0 \
    --user-data-dir="$TEMP/perf_prof_$RANDOM" "http://localhost:$PORT/#$r" 2>&1 >/dev/null \
    | grep -a "PERF" | sed -E 's/.*"(PERF[^"]*)".*/\1/'
done
kill $SRV 2>/dev/null
