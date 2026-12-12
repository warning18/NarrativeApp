// An ambush floor does not stop at the bonfire (the user's note 26, 10
// December): the climb lands on it, the ambush banner says it, and the fight
// starts with the foes first, with no Fight tap; the early floors' forced
// ambush is one (rules 5). FAST rounds skip the banner and leave the Fight
// button, but the fire is not there either.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_doors.dart';
import 'package:narrative_data_app/data/tower/tower_pouch.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/screens/tower/tower_bonfire.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_providers.dart';
import 'package:narrative_data_app/theme/stitched_ink.dart';

import 'support/fonts.dart';
import 'support/pump.dart';
import 'support/tower_screens_152.dart';

Widget _host(Widget child, {List<Override> overrides = const []}) =>
    ProviderScope(
      overrides: overrides,
      child: MaterialApp(
        theme: buildAppTheme(stitchedInkScheme(Brightness.dark)),
        home: Scaffold(body: child),
      ),
    );

void main() {
  setUp(() {
    towerPouchOverride = false;
    towerDoorsOverride = false;
    towerBonfireOn = true;
    towerAmbushSkipsFire = true;
  });
  tearDown(() {
    towerPouchOverride = null;
    towerDoorsOverride = null;
    towerBonfireOn = false;
    towerAmbushSkipsFire = false;
  });

  // One test for the two cases (a second floor test in a file leaks the
  // first's loaded data).
  testWidgets('an ambush floor: banner, then the fight, no bonfire stop',
      (tester) async {
    await tester.runAsync(loadAppFonts);
    TowerRun? run;
    for (var seed = 1; seed < 100 && run == null; seed++) {
      // Rules 21: floors 2 and 3 a forced ambush (none from rules 22).
      final r = climb152(seed, events: 0, rules: 21).copyWith(floor: 2);
      if (towerAmbushFloor(r)) run = r;
    }
    expect(run, isNotNull, reason: 'an early floor is a forced ambush');
    for (final fast in [false, true]) {
      SharedPreferences.setMockInitialValues({
        ...runPrefs152(run!, arrival: true),
        'tutorial_enabled': false,
        if (fast) 'tower_fast_rounds': true,
      });
      usePhone(tester, const Size(412, 860));
      var fights = 0;
      await tester.pumpWidget(_host(const TowerFloorScreen(), overrides: [
        towerFightLauncherProvider
            .overrideWithValue((context, run, data) async {
          fights++;
          return null;
        }),
      ]));
      await settleRounds(tester, rounds: 12, realMs: 30);
      expect(find.byKey(const Key('tower_bonfire')), findsNothing,
          reason: 'no stop at the fire on an ambush floor');
      if (fast) {
        expect(find.byKey(const Key('tower_ambush_banner')), findsNothing);
        expect(find.byKey(const Key('tower_fight')), findsWidgets,
            reason: 'FAST rounds: the Fight button, no fire');
        expect(fights, 0);
      } else {
        expect(find.byKey(const Key('tower_ambush_banner')), findsOneWidget);
        expect(fights, 0, reason: 'the fight waits for the banner');
        await tester.tap(find.byKey(const Key('tower_ambush_banner')));
        await settleRounds(tester, rounds: 6, realMs: 30);
        expect(fights, 1, reason: 'the banner closes into the fight');
      }
      await tester.pumpWidget(const SizedBox());
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 80)));
    }
  });
}
