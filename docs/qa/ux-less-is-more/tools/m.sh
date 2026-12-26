#!/bin/bash
# m.sh session shot cmds...
S=/tmp/claude-0/s/878267362588/scratchpad; n=$1; s=$2; shift 2
bash $S/ph.sh $n "$@" "wait 28" "shot $s" >/dev/null
sed -n '/^"/p' $S/players/$n/state | sed 's/ [0-9,-]*$//' | tr '\n' ' ' | cut -c1-${L:-700}; echo
grep "KEYS\|ERR" $S/players/$n/state | tr ' ' '\n' | grep -v "ladder\|fade\|feedback\|bookmark\|KEYS\|strip\|anim" | tr '\n' ' ' | cut -c1-800; echo
