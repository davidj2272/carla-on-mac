#!/bin/bash
# Stop CARLA for certain, even if it is frozen.
cd "$(dirname "$0")" && . ./common.sh
pkill -9 -f "$PAT"
[ -z "$CARLA_PAT" ] && "$W" WSS-wineserverkill >/dev/null 2>&1
for _ in $(seq 1 20); do running || { echo "CARLA stopped"; exit 0; }; sleep 0.5; done
echo "CARLA is still running and could not be stopped"; exit 1
