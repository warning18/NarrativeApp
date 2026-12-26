#!/bin/bash
# climb.sh tag max [session]: goes on until a page it does not know; prints each step, shoots each page
S=/tmp/claude-0/s/878267362588/scratchpad; cd $S; n=${3:-ux_fr}; st=players/$n/state; last=""
do_(){ bash $S/ph.sh $n "$@" >/dev/null; }
for i in $(seq 1 $2); do
  k(){ grep -q "$1" $st; }
  if k colossus_keep || k colossus_roll || k foe_turn_skip; then K=$(grep -q colossus_scene $st && echo giant || echo fight); do_ "wait 10" "shot ${K}_open_$i" "tap colossus_roll" "wait 25" "shot ${K}_die_$i"; bash fight.sh $n 60 0 | grep "^t"; c="(fight)"; do_ "wait 10"; echo "$i fight"; continue
  elif k tower_vica_ok; then c="tap tower_vica_ok"
  elif k tower_arrival_tap; then c="at 192 700"
  elif k tower_event_intro; then c="tap tower_event_intro"
  elif k tower_check_tap; then c="at 192 700"
  elif k tower_pantheon_open; then c="tap tower_pantheon_open"
  elif k "tower_pantheon@"; then c="tap tower_pouch_1"
  elif k tower_place_confirm; then c="tap tower_place_confirm"
  elif k "tower_stat_confirm" && [ "$sp" != 1 ]; then c="tap $(grep -o "tower_stat_[a-z]*@" $st|grep -v "choice\|confirm"|head -1|tr -d @)"; sp=1
  elif k tower_stat_confirm; then c="tap tower_stat_confirm"; sp=0
  elif k tower_descent_stop_go; then c="tap tower_descent_stop_go"
  elif k tower_descent_stop_choice; then c="tap $(grep -o "tower_descent_stop_choice_[0-9]" $st|head -1)"
  elif k tower_confirm; then c="tap tower_confirm"
  elif k tower_gear_replace_yes; then c="tap tower_gear_replace_yes"
  elif k tower_card_detail; then c="tap tower_take"
  elif k "tower_card_1@"; then c="tap tower_card_1"
  elif k "tower_card_0@"; then c="tap tower_card_0"
  elif k "tower_card_[2-5]@"; then c="tap $(grep -o "tower_card_[2-5]" $st|head -1)"
  elif k tower_pouch_take && [ "$pp" != 1 ]; then c="tap tower_pouch_1"; pp=1
  elif k tower_pouch_take; then c="tap tower_pouch_take"; pp=0
  elif k tower_event_face; then c="tap tower_event_face"
  elif k fight_enter_battle; then c="tap fight_enter_battle"
  elif k tower_fight@; then c="tap tower_fight"
  elif k tower_door_take; then c="tap tower_door_take"
  elif k tower_door_1@; then c="tap tower_door_1"
  elif k tower_foe_banner; then c="tap tower_foe_banner"
  elif k "descent_way_" && [ "$dw" != 1 ]; then c="tap $(grep -o "descent_way_[a-z0-9]*" $st|tail -1)"; dw=1
  elif k "descent_go"; then c="tap descent_go"; dw=0
  elif k tower_market_leave; then c="tap tower_market_leave"
  elif k tower_parley_talk; then c="tap tower_parley_fight"
  elif k tower_shortcut_decline; then c="tap tower_shortcut_decline"
  elif k tower_bargain_refuse; then c="tap tower_bargain_refuse"
  elif k tower_oath_not_now; then c="tap tower_oath_not_now"
  elif k tower_refuse; then c="tap tower_refuse"
  else echo "UNKNOWN"; break; fi
  kk=$(echo "$c" | sed "s/tap //;s/at 192 700/$(k tower_arrival_tap && echo arrival || echo check)/;s/_[0-9]$//"); do_ "wait 10" "shot K_${kk}_$i" "$c" "wait 30"; echo "$i $c"
  if [ "$c" = "$last" ]; then same=$((same+1)); [ $same -ge 3 ] && { echo STUCK; break; }; else same=0; fi; last="$c"
done
sed -n '/^"/p' $st | sed 's/ [0-9,-]*$//' | tr '\n' ' ' | cut -c1-900; echo
grep "KEYS\|ERR" $st | tr ' ' '\n' | grep -v "ladder\|fade\|feedback\|bookmark\|KEYS\|strip\|anim" | tr '\n' ' ' | cut -c1-900; echo
