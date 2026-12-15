#!/bin/bash
# xgregorm 2026-12-15: po skonceni serie (subor <out>Done) spusti dalsi retazec. Pouzitie: xgregorm_after.sh <subor_Done> <MEMHIGH> <meno> a.json ...
F="$1"; M="$2"; shift 2
until [ -f "$F" ]; do sleep 60; done
cd ~/VaN3Twin/ns-3-dev && MEMHIGH=$M xgregorm_logs/xgregorm_chain.sh "$@"
