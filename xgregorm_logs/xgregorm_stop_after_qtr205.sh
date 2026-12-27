#!/bin/bash
# xgregorm: po dobehnuti N245QTR15_s205 zastavi retazec d245b (MIXP s205 bezi v d245c ako N245MIXPx)
cd ~/VaN3Twin/ns-3-dev
until grep -q 'Wall clock' xgregorm_logs/d245b/N245QTR15_s205.log 2>/dev/null; do sleep 20; done
sleep 15
systemctl --user stop run-rbf6bd1a503bd4a8db0a2452b05360878.scope
sleep 5
rm -f xgregorm_logs/d245b/N245MIXP_s205.log; rm -rf src/automotive/examples/xgregorm_N245MIXP_s205 xgregorm_tmp_N245MIXP_s205
date
