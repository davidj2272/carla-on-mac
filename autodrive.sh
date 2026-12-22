#!/bin/bash
# Watch a self-driving car. Usage: autodrive.sh [other cars, default 10] [cautious|normal|aggressive]
cd "$(dirname "$0")" || exit 1
export DRIVER="automatic_control.py --agent Behavior --loop --behavior ${2:-normal}"
export HINT="The car in the 'pygame window' is driving itself. Click it and press Esc to quit."
exec ./play.sh "${1:-10}"
