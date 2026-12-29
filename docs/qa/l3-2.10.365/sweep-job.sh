#!/bin/bash
# usage: job.sh name ENV=... ENV=...
cd /home/user/NarrativeApp
export PATH=/root/flutter/bin:$PATH
name=$1; shift
env "$@" TOWER_SWEEP_OUT=/tmp/claude-0/l3/g/$name.jsonl flutter test --timeout none test/qa_tower_sweep_test.dart > /tmp/claude-0/l3/g/log_$name.txt 2>&1
echo done $name >> /tmp/claude-0/l3/g/done.txt
