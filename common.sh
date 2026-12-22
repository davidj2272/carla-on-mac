# Shared by the CARLA scripts.
W="$HOME/Applications/Sikarugir/CARLA.app/Contents/MacOS/launcher"
PAT="${CARLA_PAT:-^C:.carla.*CarlaUE4-Win64-Shipping}"   # anchored, so it only matches CARLA itself
MIN_START="${MIN_START:-50}"   # % of memory that must be free to start
MIN_RUN="${MIN_RUN:-25}"       # CARLA is killed if free memory drops below this %
MAX_SWAP_GROWTH=3000           # ...or if swap grows by more than this many MB
free_pct() { sysctl -n kern.memorystatus_level; }
swap_mb() { sysctl -n vm.swapusage | sed -E 's/.*used = ([0-9]+).*/\1/'; }
listening() { lsof -nP -iTCP:2000 -sTCP:LISTEN >/dev/null 2>&1; }
running() { pgrep -f "$PAT" >/dev/null; }
MAX_CARLA="${MAX_CARLA:-7000}"   # MB CARLA itself may use
carla_mb() { footprint -f bytes -p "$(pgrep -f "$PAT" | head -1)" 2>/dev/null | grep -oE 'Footprint: [0-9]+' | head -1 | awk '{printf "%d", $2/1048576}'; }
