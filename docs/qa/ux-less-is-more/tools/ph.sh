#!/bin/bash
# play.sh start <name> [lang] [width] [height] [save]   opens the app
# play.sh <name> "<command>" ["<command>"...]           does them, prints the screen
S=/tmp/claude-0/s/878267362588/scratchpad; export PATH=/root/flutter/bin:$PATH
if [ "$1" = start ]; then
  d=$S/players/$2; mkdir -p $d; rm -f $d/state $d/cmd
  [ -n "$6" ] && cp $S/saves/$6/prefs.json $d/prefs.json
  cd $S/sim
  QA_HAND=$d QA_HAND_LANG=${3:-en} QA_HAND_WIDTH=${4:-384} QA_HAND_HEIGHT=${5:-832} QA_HAND_BARS=$([ "${5:-832}" = 640 ] && echo 24,48 || echo 41,48) QA_HAND_PRACTICE=${PRACTICE:-0} nohup flutter test --dart-define=SIMPLE_FIGHT=true test/zz_hand_test.dart > $d/app.log 2>&1 &
  n=$2
else
  d=$S/players/$1; n=$1; shift; rm -f $d/state; printf '%s\n' "$@" > $d/cmd.new; mv $d/cmd.new $d/cmd
fi
for i in $(seq 1 1100); do [ -f $S/players/$n/state ] && break; sleep .1; done
[ -f $S/players/$n/state ] && cat $S/players/$n/state || { echo "no answer in 110 s"; tail -3 $S/players/$n/app.log; }
echo "picture: $S/players/$n/screen.png"
