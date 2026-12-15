#!/bin/bash
# xgregorm 2026-12-15: po dobehnuti QD_s201 zastavi linku qred (stara verzia q-red), stare logy presunie a spusti qred v2
cd ~/VaN3Twin/ns-3-dev
until grep -q 'Wall clock' xgregorm_logs/qred/QD_s201.log 2>/dev/null && grep -q '^XGREGORM-V2V,' xgregorm_logs/qred/QD_s201.log; do sleep 60; done
systemctl --user stop run-re060e8a3f3014ab68bf0b15fe083b5c4.scope
sleep 10
mkdir -p xgregorm_logs/qred/v1_stara
for c in QR10 QR20 QTR15; do mv xgregorm_logs/qred/${c}_s201.log xgregorm_logs/qred/v1_stara/ 2>/dev/null; done
MEMHIGH=7G xgregorm_logs/xgregorm_chain.sh chain_qred2 xgregorm_logs/qred.json
