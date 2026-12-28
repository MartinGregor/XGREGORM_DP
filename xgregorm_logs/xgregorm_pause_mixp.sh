#!/bin/bash
# xgregorm 2026-12-15: pozastavi behy MIXP (ns-3 + SUMO), kym nedobehnu behy N500*_s1, potom ich pusti dalej
cd ~/VaN3Twin/ns-3-dev
pids=$(pgrep -f "xgregorm_MIXP_s20[0-9]" | tr '\n' ' ')
echo "$(date) STOP $pids" >> xgregorm_logs/pause_mixp.log
kill -STOP $pids
until grep -q "Wall clock" xgregorm_logs/big500/N500Q_s1.log && grep -q "Wall clock" xgregorm_logs/big500/N500QFT_s1.log; do sleep 30; done
kill -CONT $pids
echo "$(date) CONT $pids" >> xgregorm_logs/pause_mixp.log
