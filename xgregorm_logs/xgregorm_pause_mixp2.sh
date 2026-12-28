#!/bin/bash
# xgregorm 2026-12-15: pozastavi MIXP_s204/205, big scope na 16G, kym N500MIX/MIXP_s1 nedobehnu; potom spat (big 13G)
cd ~/VaN3Twin/ns-3-dev
B=run-r3b305a163a9b4d22a60652553fa44a1c.scope
pids=$(pgrep -f "xgregorm_MIXP_s20[45]" | tr '\n' ' ')
echo "$(date) STOP $pids" >> xgregorm_logs/pause_mixp.log
kill -STOP $pids
systemctl --user set-property --runtime $B MemoryHigh=16G
until grep -q "Wall clock" xgregorm_logs/big500/N500MIX_s1.log && grep -q "Wall clock" xgregorm_logs/big500/N500MIXP_s1.log; do sleep 30; done
kill -CONT $pids
systemctl --user set-property --runtime $B MemoryHigh=13G
echo "$(date) CONT $pids, big 13G" >> xgregorm_logs/pause_mixp.log
