#!/usr/bin/env bash

ram="$(free -m | awk '/Mem:/ {print $3"MB/"$2"MB"}')"

# CPU usage from /proc/stat delta (instant, no 1s sleep like vmstat 1 2)
state_file="${XDG_RUNTIME_DIR:-/tmp}/tmux-cpu-${USER:-$(id -u)}"
read -r _ user nice system idle iowait irq softirq steal _ < /proc/stat
total=$((user + nice + system + idle + iowait + irq + softirq + steal))
idle_total=$((idle + iowait))

cpu="--"
if [[ -r "$state_file" ]]; then
  read -r prev_total prev_idle < "$state_file"
  diff_total=$((total - prev_total))
  diff_idle=$((idle_total - prev_idle))
  if ((diff_total > 0)); then
    cpu="$(( (diff_total - diff_idle) * 100 / diff_total ))%"
  fi
fi

printf '%s %s\n' "$total" "$idle_total" > "$state_file"

echo " mem: $ram | cpu: $cpu "
