// QA guard (the user's note 26 of 10 December, built by UX in v2.10.291): an
// ambush floor goes straight into the fight, with no stop at the bonfire and no
// Fight button: the banner, one tap on it, the fight. UX's test holds one early
// floor with the flow flag set by hand; this holds, on the live rules, each
// early floor (2 and 3, the forced ambushes; floor 1 is the calm first fight)
// and the app's default of the flag, which the tests
// turn off (test/flutter_test_config.dart): a test-only flag must not hide a
// regression in the app.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/screens/tower/tower_bonfire.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_providers.dart';
import 'package:narrative_data_app/theme/stitched_ink.dart';

import 'support/bundle.dart';
import 'support/fonts.dart';
import 'support/pump.dart';
import 'support/tower_screens_152.dart';

void main() {
  freshBundlePerTest();
  setUp(() {
    towerBonfireOn = true;
    towerAmbushSkipsFire = true;
  });
  tearDown(() {
    towerBonfireOn = false;
    towerAmbushSkipsFire = false;
  });

  test('the app has the ambush straight into the fight on by default', () {
    // The tests turn the flag off (flutter_test_config.dart), so the app's own
    // default is read from the source.
    final src = File('lib/screens/tower/tower_floor_screen.dart')
        .readAsStringSync();
    expect(
      src.contains('bool towerAmbushSkipsFire = true;'),
      isTrue,
      reason: 'the ambush flow is off in the app',
    );
  });

  /// [run] landed on, the real screen, the fights it launches counted.
  Future<int Function()> land(WidgetTester tester, TowerRun run) async {
    await tester.runAsync(loadAppFonts);
    SharedPreferences.setMockInitialValues({
      ...runPrefs152(run, arrival: true),
      'tutorial_enabled': false,
    });
    usePhone(tester, const Size(412, 860));
    var fights = 0;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          towerFightLauncherProvider.overrideWithValue((
            context,
            run,
            data,
          ) async {
            fights++;
            return null;
          }),
        ],
        child: MaterialApp(
          theme: buildAppTheme(stitchedInkScheme(Brightness.dark)),
          home: const Scaffold(body: TowerFloorScreen()),
        ),
      ),
    );
    await settleRounds(tester, rounds: 12, realMs: 30);
    return () => fights;
  }

  Future<void> straightIn(WidgetTester tester, TowerRun run) async {
    final fights = await land(tester, run);
    expect(
      find.byKey(const Key('tower_bonfire')),
      findsNothing,
      reason: 'the ambush floor stops at the bonfire',
    );
    expect(
      find.byKey(const Key('tower_ambush_banner')),
      findsOneWidget,
      reason: 'no ambush banner',
    );
    expect(fights(), 0, reason: 'the fight starts under the banner');
    await tester.tap(find.byKey(const Key('tower_ambush_banner')));
    await settleRounds(tester, rounds: 6, realMs: 30);
    expect(fights(), 1, reason: 'the banner did not close into the fight');
    expect(find.byKey(const Key('tower_bonfire')), findsNothing);
    await tester.pumpWidget(const SizedBox());
  }

  for (final floor in [2, 3]) {
    testWidgets('early floor $floor: banner, then the fight, no bonfire', (
      tester,
    ) async {
      // Rules 21: floors 2 and 3 a forced ambush (none from rules 22).
      final run = climb152(11, events: 0, rules: 21).copyWith(floor: floor);
      expect(towerAmbushFloor(run), isTrue, reason: 'floor $floor');
      await straightIn(tester, run);
    });
  }
}
