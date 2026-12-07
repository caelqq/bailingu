#!/bin/bash
# Loads every screen in a DEBUG web server and reports Flutter overflow errors from the browser console.
# Start the server first:  flutter run -d web-server --web-port 8770 --dart-define=SHOTS=true
# Usage: tools/overflow_sweep.sh [port]      (runs 4 browsers at once; prints only problems + a summary)
# (The phone frame is a fixed 390 x 844 now, so only one width is tested; ?w= is ignored.)
PORT=${1:-8770}
CH="/c/Program Files/Google/Chrome/Application/chrome.exe"
ROUTES=(
"/?demo=1" "/?" "/games" "/words?demo=1" "/words" "/progress?demo=1" "/progress" "/add-word"
"/game?word=iring" "/game?word=tarantula" "/game?word=kabayo" "/game?coop=1&word=kabayo" "/game?coop=1&fill=1&word=iring"
"/game?listen=1&word=iring" "/game?listen=1&fill=1&word=iro" "/game?fill=1&word=kabayo" "/game?fill=1&word=iro" "/game?solo=1" "/results?coop=1&new=iro,lola&badge=1" "/results"
)
check() {
  w=$1; ts=$2; r=$3; sep='?'; [[ "$r" == *\?* ]] && sep='&'
  out=$("$CH" --headless=new --disable-gpu --window-size=1000,1800 --virtual-time-budget=30000 --enable-logging=stderr --v=0 \
    --user-data-dir="$TEMP/sweep_prof_$$_$RANDOM" "http://localhost:$PORT/#${r}${sep}w=$w&ts=$ts" 2>&1 >/dev/null \
    | grep -a CONSOLE | grep -aE "overflowed|EXCEPTION CAUGHT" | cut -c1-160 | head -2)
  [ -n "$out" ] && echo "FAIL $w x$ts $r :: $out" || echo "ok   $w x$ts $r"
}
export -f check; export CH PORT
for w in 390; do for ts in 1 1.3; do for r in "${ROUTES[@]}"; do printf '%s\0%s\0%s\0' "$w" "$ts" "$r"; done; done; done \
  | xargs -0 -n3 -P4 bash -c 'check "$0" "$1" "$2"'
