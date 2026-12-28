#!/bin/bash
# xgregorm 2026-12-21: N500QFT_s3 pozastavene pre plny swap; pusti ho, ked dobehne PQTI1_s3 alebo N500Q_s3
cd ~/VaN3Twin/ns-3-dev
until grep -q 'Wall clock' xgregorm_logs/bolo/PQTI1_s3.log xgregorm_logs/big500/N500Q_s3.log 2>/dev/null; do sleep 30; done
sleep 30; kill -CONT 10575 10577; date
