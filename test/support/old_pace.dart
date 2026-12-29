// The fight's pace before v2.10.392 (Settings: Action pace and Animation
// speed at Fast): tests that pump fixed times to watch a word, an effect or a
// turn play at that pace, as the default (Normal, 1.5 times as long) is
// slower than the timings they were written against.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/theme/fight_pace.dart';

void useOldPace() {
  setUp(() {
    PaceNow.chosenAction = FightPace.fast.factor;
    PaceNow.chosenAnim = FightPace.fast.factor;
  });
  tearDown(() {
    PaceNow.chosenAction = FightPace.normal.factor;
    PaceNow.chosenAnim = FightPace.normal.factor;
  });
}
