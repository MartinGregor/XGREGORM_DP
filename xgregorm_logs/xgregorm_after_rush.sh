#!/bin/bash
# xgregorm 2026-12-21: po konci big500 (pid $1) a spicky rush2 spusti 750/1000 aut (behy len s viac autami idu na koniec)
while kill -0 $1 2>/dev/null; do sleep 60; done
sleep 120
while [ ! -f ~/VaN3Twin/ns-3-dev/xgregorm_logs/rush/rushDone ] || pgrep -f 'series.py xgregorm_logs/rush2.json' >/dev/null; do sleep 120; done
cd ~/VaN3Twin/ns-3-dev && MEMHIGH=15G exec bash xgregorm_logs/xgregorm_chain.sh chain_B3 xgregorm_logs/big500.json xgregorm_logs/big750.json xgregorm_logs/big1000b.json
