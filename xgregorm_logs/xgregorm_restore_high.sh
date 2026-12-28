#!/bin/bash
# xgregorm 2026-12-15: po obnoveni behov N500 vrati limity pamate cgroup (big 13G, mixp 6G)
cd ~/VaN3Twin/ns-3-dev
until grep -q "CONT 7472" xgregorm_logs/pause_mixp.log; do sleep 30; done
systemctl --user set-property --runtime run-r3b305a163a9b4d22a60652553fa44a1c.scope MemoryHigh=13G
systemctl --user set-property --runtime run-re6969a27ecad46bf8f5cb89d582fd9ad.scope MemoryHigh=6G
echo "$(date) limity vratene big 13G mixp 6G" >> xgregorm_logs/pause_mixp.log
