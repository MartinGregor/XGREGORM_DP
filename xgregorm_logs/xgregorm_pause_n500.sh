#!/bin/bash
# xgregorm 2026-12-15: pri nedostatku pamate pozastavi behy N500*_s1 (ns-3 + SUMO), kym nedobehnu MIXP_s201-203, potom ich pusti dalej
cd ~/VaN3Twin/ns-3-dev
pids=$(pgrep -f "xgregorm_N500MIXP?_s1" | tr '\n' ' ')
echo "$(date) STOP $pids" >> xgregorm_logs/pause_mixp.log
kill -STOP $pids
until grep -q "Wall clock" xgregorm_logs/mixp/MIXP_s201.log && grep -q "Wall clock" xgregorm_logs/mixp/MIXP_s202.log && grep -q "Wall clock" xgregorm_logs/mixp/MIXP_s203.log; do sleep 30; done
kill -CONT $pids
echo "$(date) CONT $pids" >> xgregorm_logs/pause_mixp.log
