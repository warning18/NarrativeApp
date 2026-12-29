// QA guard (the user's note of 29 December 2026 on 2.10.548, and before it the
// one of 8 December on the weather's pop-in): no notice of the Tower, the
// Green Descent or a fight closes by itself; a tap closes it.
// Each is left alone for a minute of its own clock, then tapped:
// - the ambush's banner (tower_popins.dart);
// - a floor's arrival with no weather in it, and a plain floor's band
//   (tower_arrival.dart; the weather's is qa_tower_arrival_stays_test.dart);
// - the line at the top of the Tower: a clan's standing, a fight taken up
//   again (tower_offer_view.dart's showTowerStandingToast).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_floor_effects.dart';
import 'package:narrative_data_app/screens/tower/tower_arrival.dart';
import 'package:narrative_data_app/screens/tower/tower_offer_view.dart'
    show showTowerStandingToast;
import 'package:narrative_data_app/screens/tower/tower_popins.dart';

import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';

const _elite = TowerFloorEffect(
    kind: TowerFloorEffectKind.elite,
    nameKey: 'tower_floor_elite',
    lineKey: 'tower_arrival_elite_line',
    red: true);

void main() {
  Future<void> show(WidgetTester tester, Widget child) async {
    await tester.runAsync(loadAppFonts);
    mockTts();
    SharedPreferences.setMockInitialValues({'tutorial_enabled': false});
    // As the app plays it (the tests' own default closes the weather's).
    towerArrivalWeatherStays = true;
    addTearDown(() => towerArrivalWeatherStays = false);
    usePhone(tester, const Size(384, 832));
    await tester.pumpWidget(ProviderScope(
        child: MaterialApp(
            home: Scaffold(
                body: Stack(children: [Positioned.fill(child: child)])))));
    await settleRounds(tester, rounds: 6, realMs: 20);
  }

  /// A minute in steps, [shown] at each of them; then the tap that closes it.
  Future<void> waits(WidgetTester tester, Finder shown, String what,
      {int Function()? closed}) async {
    expect(shown, findsOneWidget, reason: '$what: shown');
    for (var i = 1; i <= 12; i++) {
      for (var j = 0; j < 5; j++) {
        await tester.pump(const Duration(seconds: 1));
      }
      expect(closed?.call() ?? 0, 0,
          reason: '$what closed by itself within ${i * 5} s');
      expect(shown, findsOneWidget,
          reason: '$what gone by itself within ${i * 5} s');
    }
    await tester.tapAt(tester.getCenter(shown));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    if (closed == null) {
      expect(shown, findsNothing, reason: '$what: a tap closes it');
    } else {
      expect(closed(), 1, reason: '$what: a tap closes it, once');
    }
  }

  testWidgets('the ambush banner', (tester) async {
    var closed = 0;
    await show(tester, TowerAmbushBanner(onClose: () => closed++));
    await waits(tester, find.byKey(const Key('tower_ambush_banner')),
        'the ambush banner',
        closed: () => closed);
  });

  for (final (name, effects) in [
    ('an Elite floor\'s arrival', const [_elite]),
    ('a plain floor\'s band', const <TowerFloorEffect>[]),
  ]) {
    testWidgets(name, (tester) async {
      var closed = 0;
      await show(tester,
          TowerArrival(floor: 7, effects: effects, onClose: () => closed++));
      await waits(tester, find.byKey(const Key('tower_arrival')), name,
          closed: () => closed);
    });
  }

  testWidgets('the line at the top of the Tower', (tester) async {
    late BuildContext page;
    await show(tester, Builder(builder: (c) {
      page = c;
      return const SizedBox.expand();
    }));
    showTowerStandingToast(page, 'The Penitents think more of you.');
    await settleRounds(tester, rounds: 6, realMs: 20);
    await waits(tester, find.byKey(const Key('tower_standing_toast')),
        'the line at the top');
  });
}
