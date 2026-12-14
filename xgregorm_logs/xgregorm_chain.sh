#!/bin/bash
# xgregorm 2026-12-14: spusti viac serii za sebou v jednej cgroup (MemoryHigh=MEMHIGH).
# Pouzitie: MEMHIGH=13G xgregorm_logs/xgregorm_chain.sh meno a.json b.json ...  (vystup xgregorm_logs/meno.out)
L="$(cd "$(dirname "$0")" && pwd)"; N="$1"; shift
CMD=""; for s in "$@"; do CMD="$CMD python3 '$L/xgregorm_series.py' '$s';"; done
setsid nohup systemd-run --user --scope -p MemoryHigh=${MEMHIGH:-17G} -p MemorySwapMax=8G bash -c "$CMD" > "$L/$N.out" 2>&1 < /dev/null &
