#!/bin/bash
cd $(git rev-parse --show-toplevel); export PATH=/root/flutter/bin:$PATH
name=$1; shift
env "$@" TOWER_SWEEP_OUT=${OUT:-/tmp/l3}/$name.jsonl flutter test --timeout none test/qa_tower_sweep_test.dart > ${OUT:-/tmp/l3}/log_$name.txt 2>&1
echo "$name rc=$?" >> ${OUT:-/tmp/l3}/done.txt
