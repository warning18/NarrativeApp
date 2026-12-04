// The Tower's switches as v2.10.161 played them, before the user's "all
// recommended" (v2.10.162 turned on the six new-player trials, the blow cap
// and calling mastery): for the tests that check the rules those trials
// change (the stall's full prices, Heat 1 after a win only, two stat cards a
// hand, the old curve).
import 'package:narrative_data_app/data/tower/tower_early.dart';
import 'package:narrative_data_app/data/tower/tower_gentle_start.dart';
import 'package:narrative_data_app/data/tower/tower_mastery.dart';
import 'package:narrative_data_app/data/tower/tower_pace.dart';

/// Every v2.10.162 default back off (call at the top of `main()`, so the
/// runs built as the file loads see it too).
void towerPlayV161Defaults() => _set(false);

/// The live defaults again.
void towerPlayLiveDefaults() => _set(null);

void _set(bool? on) {
  towerMageManaOverride = on;
  towerEarlyDieOverride = on;
  towerOneStatCardOverride = on;
  towerShortWardensOverride = on;
  towerEarlyEmbersOverride = on;
  towerCheapMerchantOverride = on;
  towerBlowCapOverride = on;
  towerMasteryOverride = on;
}
