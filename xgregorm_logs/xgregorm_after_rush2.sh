#!/bin/bash
# xgregorm 2026-12-22: po spicke (rush2) spusti 280 aut d280b (potrebuje ~10 GB) a sucasne 750/1000 aut (spicka s nimi sucasne nezmesti)
while [ ! -f ~/VaN3Twin/ns-3-dev/xgregorm_logs/rush/rushDone ] || pgrep -f 'series.py xgregorm_logs/rush2.json' >/dev/null; do sleep 120; done
sleep 120
cd ~/VaN3Twin/ns-3-dev
MEMHIGH=10G bash xgregorm_logs/xgregorm_chain.sh chain_E4 xgregorm_logs/d280b.json
sleep 60
MEMHIGH=11G bash xgregorm_logs/xgregorm_chain.sh chain_B4 xgregorm_logs/big500.json xgregorm_logs/big750.json xgregorm_logs/big1000b.json
