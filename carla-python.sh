#!/bin/bash
# Run a script with the Windows Python 3.12 + carla package inside the CARLA wrapper.
# Usage: carla-python.sh script.py [args]   (CARLA must already be running)
C="$HOME/Applications/Sikarugir/CARLA.app/Contents"; D="$C/SharedSupport/prefix/drive_c"
[ -f "$1" ] || { echo "usage: $0 script.py [args]"; exit 2; }
script="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"; shift
id="run_$$"; bat="$D/$id.bat"; out="$D/$id.log"; rc="$D/$id.rc"
win() { printf 'Z:%s' "$1" | tr '/' '\\'; }
args=""; for a in "$@"; do args="$args \"$a\""; done
printf '@echo off\r\ncd /d "%s"\r\nC:\\Python312\\python.exe -X %s -u "%s"%s > C:\\%s.log 2>&1\r\necho %%ERRORLEVEL%% > C:\\%s.rc\r\n' \
  "$(win "$PWD")" "$id" "$(win "$script")" "$args" "$id" "$id" > "$bat"
: > "$out"; tail -f "$out" & t=$!
trap 'pkill -f "python.exe -X $id " 2>/dev/null; kill $t; wait $t 2>/dev/null; rm -f "$bat" "$out" "$rc"' EXIT
trap 'exit 130' INT TERM
"$C/MacOS/launcher" "C:\\$id.bat" > /dev/null 2>&1 < /dev/null &
sleep 2; while [ ! -s "$rc" ]; do sleep 0.3; pgrep -x wineserver >/dev/null || pgrep -f "bin/wineserver" >/dev/null || { echo "CARLA was shut down"; exit 1; }; done
sleep 0.5; exit "$(tr -dc '0-9' < "$rc")"
