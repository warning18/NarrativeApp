#!/bin/bash
cd /home/user/NarrativeApp
export PATH=/root/flutter/bin:$PATH
u=$1; h=$2
TOWER_SWEEP_OUT=/tmp/claude-0/l3/w_${u}_$h.jsonl TOWER_SWEEP_FIRST=2001 TOWER_SWEEP_COUNT=1500 TOWER_SWEEP_HEATS=$h TOWER_SWEEP_POLICIES=greedy,spell TOWER_SWEEP_UNLOCKS=$u TOWER_SWEEP_CALLINGS=warrior TOWER_SWEEP_CROSS=1 flutter test --timeout none test/qa_tower_sweep_test.dart > /tmp/claude-0/l3/logw_${u}_$h.txt 2>&1
echo done $u $h >> /tmp/claude-0/l3/done_w.txt
