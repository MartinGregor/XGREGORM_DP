#!/bin/bash
# xgregorm: zmrazi beh 1000 aut pri voľnom swape < 400 MB, rozmrazi pri > 3000 MB (po pridaní swapu)
S=/sys/fs/cgroup/user.slice/user-1000.slice/user@1000.service/app.slice/run-r1efffb92ccc24ee1afc2d0167bac242e.scope
while [ -d $S ]; do
  f=$(free -m|awk '/Swap/{print $4}'); z=$(cat $S/cgroup.freeze)
  if [ $f -lt 400 ] && [ $z = 0 ]; then echo 1 > $S/cgroup.freeze; echo "$(date) FREEZE swapfree=$f"; fi
  if [ $f -gt 3000 ] && [ $z = 1 ]; then echo 0 > $S/cgroup.freeze; echo "$(date) THAW swapfree=$f"; fi
  sleep 5
done
