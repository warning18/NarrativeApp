#!/bin/bash
# fight.sh <session> [max] : plays the open fight to its end, one beginner's choice a turn
S=/tmp/claude-0/s/878267362588/scratchpad; n=$1; st=$S/players/$n/state
for i in $(seq 1 ${2:-80}); do
  if grep -q "strip_sheet_close" $st; then bash $S/ph.sh $n "tap strip_sheet_close" "wait 8" >/dev/null
  elif grep -q "colossus_keep" $st; then
    w=$(grep -A0 '" 192,7[01]' $st | head -1)
    r=$(cat $st | grep -c "colossus_reroll")
    if echo "$w" | grep -qi "Raté\|Miss\|Mana\|Garde\|Guard" && [ $r -gt 0 ] && [ "$rr" != 1 ]; then rr=1; c="tap colossus_reroll"; else rr=0; c="tap colossus_keep"; echo "t$i $(sed -n 's/^"\([0-9]*\/[0-9]*\)".*/\1/p' $st | tr '\n' ' ') | $w"; fi
    bash $S/ph.sh $n "$c" "wait $([ $rr = 1 ] && echo 25 || echo 40)" >/dev/null
  elif grep -q "colossus_roll" $st; then bash $S/ph.sh $n "tap colossus_roll" "wait 35" > /dev/null
  elif grep -q "foe_turn_skip" $st; then bash $S/ph.sh $n "wait 20" > /dev/null
  else z=$((z+1)); [ $z -gt 3 ] && break; bash $S/ph.sh $n "wait 20" > /dev/null; continue; fi; z=0
done
grep -v KEYS $st | cut -c1-300 | head -${3:-45}; grep "KEYS\|ERR" $st | cut -c1-900
