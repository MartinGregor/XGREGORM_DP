#!/bin/bash
# xgregorm 2026-12-15: strazca pamate - pri MemAvailable < 1500 MB pozastavi najmladsiu simulaciu (ns-3 + SUMO),
# pri > 4500 MB pusti najstarsiu pozastavenu. Procesy sa hladaju podla mena (comm), nie podla argumentov. Zaznam guard2.log
cd ~/VaN3Twin/ns-3-dev; L=xgregorm_logs/guard2.log
nm() { tr '\0' ' ' < /proc/$1/cmdline | grep -o 'xgregorm_[A-Za-z0-9]*_s[0-9]*' | head -1; }
while true; do
  av=$(awk '/MemAvailable/{print int($2/1024)}' /proc/meminfo)
  if [ "$av" -lt 1500 ]; then
    p=$(ps -C ns3-dev-xgregor -o pid=,etimes=,stat= --sort=etimes | awk '$3 !~ /T/ {print $1; exit}')
    if [ -n "$p" ]; then n=$(nm $p); s=$(ps -C sumo -o pid=,args= | awk -v n="examples/$n/" 'index($0,n){print $1}')
      kill -STOP $p $s; echo "$(date +%F_%T) avail $av STOP $n $p $s" >> $L; sleep 90; fi
  elif [ "$av" -gt 4500 ]; then
    p=$(ps -C ns3-dev-xgregor -o pid=,etimes=,stat= --sort=-etimes | awk '$3 ~ /T/ {print $1; exit}')
    if [ -n "$p" ]; then n=$(nm $p); s=$(ps -C sumo -o pid=,args= | awk -v n="examples/$n/" 'index($0,n){print $1}')
      kill -CONT $p $s; echo "$(date +%F_%T) avail $av CONT $n $p $s" >> $L; sleep 180; fi
  fi
  sleep 15
done
