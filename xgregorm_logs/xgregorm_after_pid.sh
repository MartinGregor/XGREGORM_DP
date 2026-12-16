#!/bin/bash
# xgregorm: pocka na koniec procesu (PID) a spusti retazec: xgregorm_after_pid.sh <pid> <MEMHIGH> <meno> spec...
pid=$1; mh=$2; name=$3; shift 3
while kill -0 $pid 2>/dev/null; do sleep 60; done
cd ~/VaN3Twin/ns-3-dev && MEMHIGH=$mh exec bash xgregorm_logs/xgregorm_chain.sh $name "$@"
