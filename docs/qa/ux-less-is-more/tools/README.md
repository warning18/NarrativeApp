# Counting a screen again

To compare a page before and after a change (the "before" is in
`counts-2.10.512/`, one line a screen):

1. Copy `census.dart.txt` to `test/support/zz_census.dart` and
   `hand_test.dart.txt` to `test/zz_hand_test.dart`. Never commit those two.
2. `ph.sh start <name> <fr|en> 384 832 [save]` opens the app; `ph.sh <name>
   "tap <key>" "wait 28" "shot <page>"` plays and counts the page. The paths at
   the top of the scripts are those of the first count: change them.
3. `census_show.py <file>` prints the counts, `rank.py` the ranking.
