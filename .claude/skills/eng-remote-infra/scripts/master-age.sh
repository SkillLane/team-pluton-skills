#!/bin/sh
# master-age.sh <socket-path> [limit-seconds]
# Local check (no SSH traffic) of the user's ControlMaster for one host: finds the `ssh -fN` process that owns the
# socket and reports how long it has been up against the 3-hour limit (default 10800 s).
#   exit 0  alive and inside the limit     prints: pid=<pid> age=<s>s remaining=<s>s
#   exit 1  no master process / no socket  prints: NONE
#   exit 2  alive but past the limit       prints: pid=… age=… remaining=<negative>s EXPIRED
set -u
sock="${1:?usage: master-age.sh <socket-path> [limit-seconds]}"
limit="${2:-10800}"
name="$(basename "$sock")"

pid="$(pgrep -f -- "ControlPath=[^ ]*${name}" | head -n 1)"
if [ -z "$pid" ] || [ ! -S "$sock" ]; then
  echo "NONE"
  exit 1
fi

start="$(LC_ALL=C ps -o lstart= -p "$pid" | sed 's/^ *//; s/ *$//')"
if date -j >/dev/null 2>&1; then
  started="$(LC_ALL=C date -j -f '%a %b %d %T %Y' "$start" +%s)"   # macOS / BSD date
else
  started="$(date -d "$start" +%s)"                                 # GNU date
fi
now="$(date +%s)"
age=$((now - started))
remaining=$((limit - age))

if [ "$remaining" -le 0 ]; then
  echo "pid=${pid} age=${age}s remaining=${remaining}s EXPIRED"
  exit 2
fi
echo "pid=${pid} age=${age}s remaining=${remaining}s"
