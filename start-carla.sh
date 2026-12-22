#!/bin/bash
# Start one CARLA server, watched by guard.sh.
cd "$(dirname "$0")" && . ./common.sh
if running; then listening && { echo "CARLA is already running"; exit 0; }
  echo "A CARLA that isn't responding is running. Run stop-carla.sh first."; exit 1; fi
f=$(free_pct); [ "$f" -lt "$MIN_START" ] && { echo "Not starting: only $f% of memory is free (need $MIN_START%). Close some apps and try again."; exit 1; }
[ -n "$DRY" ] && { echo "would start ($f% free)"; exit 0; }
nohup ./guard.sh >/dev/null 2>&1 </dev/null &
nohup "$W" >/dev/null 2>&1 </dev/null &
for _ in $(seq 1 60); do sleep 1; listening && { echo "CARLA is ready on port 2000"; exit 0; }; done
./stop-carla.sh; echo "CARLA did not start within 60 s"; exit 1
