// QA guard (issue #1618, found by the Tower L3 of v2.10.338, fixed in
// v2.10.346): the system Back button on the Tower floor closes what is laid
// over the floor first, an open tab, then the arrival pop-in, and leaves the
// floor on the press after. It used to go straight out from under them (333
// presses in the L3 walks; 54 lost the pop-in for good), through the real app.
// The weather row's pop-in stays until a tap (towerArrivalWeatherStays, off in
// the tests, as in qa_tower_arrival_stays_test) so it can be on screen.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_floor_effects.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/tower/tower_arrival.dart';

import 'support/bundle.dart';
import 'support/fonts.dart';
import 'support/tower_screens_152.dart';

void main() {
  freshBundlePerTest();
  setUp(() => towerArrivalWeatherStays = true);
  tearDown(() => towerArrivalWeatherStays = false);

  /// A floor from the fourth on whose arrival pop-in holds a weather row.
  TowerRun weatherFloor() {
    for (var seed = 1; seed < 200; seed++) {
      for (var floor = 4; floor <= 29; floor++) {
        final start = towerStart(
            seed: seed,
            raceId: 'human',
            professionId: 'warrior',
            rules: towerRulesLive,
            data: data152,
            events: 0);
        final run = TowerRun.fromJson({
          ...start.toJson(),
          'rules': towerRulesLive,
          'weather': true,
          'floor': floor,
        });
        if (towerFloorEffectsOf(run, data152)
            .any((e) => e.kind == TowerFloorEffectKind.weather)) {
          return run;
        }
      }
    }
    throw StateError('no weather floor');
  }

  Future<Rig152> open(WidgetTester tester, {required bool arrival}) async {
    await tester.runAsync(loadAppFonts);
    final rig = Rig152(tester, '/tmp/qa_back', AppLanguage.en);
    await rig.boot(runPrefs152(weatherFloor(), arrival: arrival),
        size: const Size(412, 860));
    await rig.openTower();
    return rig;
  }

  Future<void> back(WidgetTester tester, Rig152 rig) async {
    await tester.binding.handlePopRoute();
    await rig.settle(8);
  }

  bool onFloor(Rig152 rig) => rig.has('tower_fight');
  bool left(Rig152 rig) => rig.has('tower_continue') || rig.has('menu_tower');

  testWidgets('Back closes the arrival pop-in first, then leaves the floor',
      (tester) async {
    final rig = await open(tester, arrival: true);
    expect(rig.has('tower_arrival'), isTrue, reason: 'no arrival pop-in');
    await back(tester, rig);
    expect(rig.has('tower_arrival'), isFalse,
        reason: 'Back did not close the pop-in');
    expect(onFloor(rig), isTrue, reason: 'Back left the floor from under it');
    await back(tester, rig);
    expect(left(rig), isTrue, reason: 'the second Back did not leave');
  });

  testWidgets('Back closes an open tab first, then leaves the floor',
      (tester) async {
    final rig = await open(tester, arrival: false);
    expect(rig.has('tower_arrival'), isFalse);
    expect(onFloor(rig), isTrue);
    await rig.tapKey('tower_bookmark_dice');
    expect(onFloor(rig), isFalse, reason: 'the tab did not open');
    await back(tester, rig);
    expect(onFloor(rig), isTrue, reason: 'Back did not close the tab');
    expect(left(rig), isFalse, reason: 'Back left the floor from the tab');
    await back(tester, rig);
    expect(left(rig), isTrue, reason: 'the second Back did not leave');
  });

  testWidgets('a tab over the pop-in: Back closes the tab, the pop-in, leaves',
      (tester) async {
    final rig = await open(tester, arrival: true);
    expect(rig.has('tower_arrival'), isTrue);
    await rig.tapKey('tower_bookmark_dice');
    await back(tester, rig);
    expect(left(rig), isFalse, reason: 'Back left the floor from the tab');
    expect(rig.has('tower_arrival'), isTrue,
        reason: 'the first Back closed the pop-in, not the tab');
    await back(tester, rig);
    expect(rig.has('tower_arrival'), isFalse);
    expect(onFloor(rig), isTrue, reason: 'the second Back left the floor');
    await back(tester, rig);
    expect(left(rig), isTrue, reason: 'the third Back did not leave');
  });
}
