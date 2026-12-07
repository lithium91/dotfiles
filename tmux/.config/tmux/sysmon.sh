#!/usr/bin/env bash

ram="$(free -m | awk '/Mem:/ {print $3"MB/"$2"MB"}')"
cpu="$(vmstat 1 2 | tail -1 | awk '{printf "%d%%", 100 - $15}')"

echo " mem: $ram | cpu: $cpu "
