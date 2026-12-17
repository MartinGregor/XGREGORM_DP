#!/bin/bash
# xgregorm 2026-12-17: pouzivatel hra do 23:00 -> az potom pokracovat vo fronte (bez novych behov predtym).
cd ~/VaN3Twin/ns-3-dev
while [ $(date +%H%M) -lt 2300 ] && [ $(date +%H) -gt 12 ]; do sleep 60; done
# A: Bologna Pasubio -> spicka -> 500/750/1000 (po dobehnuti PMIXP_s1, pid 96972)
setsid nohup bash xgregorm_logs/xgregorm_after_pid.sh 96972 11G chain_A xgregorm_logs/bolo_p.json xgregorm_logs/rush.json xgregorm_logs/big500.json xgregorm_logs/big750.json xgregorm_logs/big1000b.json >/dev/null 2>&1 < /dev/null &
# B: 280 aut -> MIXP v zonach (po dobehnuti N280QT_s202, pid 99126)
setsid nohup bash xgregorm_logs/xgregorm_after_pid.sh 99126 8G chain_B xgregorm_logs/d280.json xgregorm_logs/mixpz.json >/dev/null 2>&1 < /dev/null &
echo "$(date) resume started" >> xgregorm_logs/resume_2300.log
