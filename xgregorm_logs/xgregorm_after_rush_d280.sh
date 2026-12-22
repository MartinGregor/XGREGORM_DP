#!/bin/bash
# xgregorm 2026-12-21: d280b (280 aut, seedy 204-205) az po spicke rush2 (spolu sa nezmestia do pamate), paralelne s 750/1000 aut
while [ ! -f ~/VaN3Twin/ns-3-dev/xgregorm_logs/rush/rushDone ] || pgrep -f 'series.py xgregorm_logs/rush2.json' >/dev/null; do sleep 120; done
sleep 400
cd ~/VaN3Twin/ns-3-dev && MEMHIGH=7G exec bash xgregorm_logs/xgregorm_chain.sh chain_E2 xgregorm_logs/d280b.json
