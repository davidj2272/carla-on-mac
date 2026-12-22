#!/bin/bash
# Started by start-carla.sh. Force-kills CARLA before it can starve the Mac of memory.
cd "$(dirname "$0")" && . ./common.sh; s0=$(swap_mb); gone=0
while [ $gone -lt 240 ]; do
  if running; then gone=0; [ -n "$seen" ] || seen=1
    why=""; f=$(free_pct); g=$(( $(swap_mb) - s0 ))
    [ "$f" -lt "$MIN_RUN" ] && why="only $f% memory free"
    [ "$g" -gt $MAX_SWAP_GROWTH ] && why="swap grew ${g} MB"
    [ "$(pgrep -f "$PAT" | wc -l)" -gt 1 ] && why="more than one CARLA running"
    m=$(carla_mb); [ "${m:-0}" -gt "$MAX_CARLA" ] && why="CARLA used ${m} MB"
    if [ -n "$why" ]; then pkill -9 -f "$PAT"; echo "$(date '+%F %T') guard killed CARLA: $why" >> guard.log; exit; fi
  else [ -n "$seen" ] && exit; gone=$((gone+1)); fi
  sleep 0.25
done
