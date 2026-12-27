#!/bin/bash
# xgregorm: po dobehnuti oboch behov 245 aut seed 205 spusti big1000b (1000 aut, sam)
cd ~/VaN3Twin/ns-3-dev
until grep -q 'Wall clock' xgregorm_logs/d245b/N245QTR15_s205.log 2>/dev/null && grep -q 'Wall clock' xgregorm_logs/d245c/N245MIXPx_s205.log 2>/dev/null; do sleep 60; done
sleep 60
date
MEMHIGH=19G exec bash xgregorm_logs/xgregorm_chain.sh chain_H1 xgregorm_logs/big1000b.json
