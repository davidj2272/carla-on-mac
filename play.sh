#!/bin/bash
# Drive a car yourself with the keyboard. Usage: play.sh [number of other cars, default 10]
# CARLA is shut down completely when you quit.
cd "$(dirname "$0")" || exit 1; E=carla/PythonAPI/examples; n="${1:-10}"
./stop-carla.sh >/dev/null || { echo "An old CARLA could not be stopped. Restart your Mac, then try again."; exit 1; }
sleep 1; ./start-carla.sh || exit 1
finish() { trap - EXIT INT TERM; [ -n "$t" ] && { kill "$t"; wait "$t"; } 2>/dev/null; ./stop-carla.sh; }
trap finish EXIT; trap 'exit 130' INT TERM
if [ "$n" -gt 0 ]; then ./carla-python.sh "$E/generate_traffic.py" -n "$n" -w 0 --asynch >/dev/null 2>&1 & t=$!; sleep 6; fi
echo "${HINT:-Click the 'pygame window', then drive with W/A/S/D. Press Esc to quit.}"
./carla-python.sh $E/${DRIVER:-manual_control.py} --res 800x600 --filter vehicle.tesla.model3 >last-run.log 2>&1
[ -f guard.log ] && tail -1 guard.log
