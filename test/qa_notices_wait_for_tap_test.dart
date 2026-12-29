// QA guard (the user's note of 29 December 2026 on 2.10.548, and before it the
// one of 8 December on the weather's pop-in): no notice of the Tower, the
// Green Descent or a fight closes by itself; a tap closes it.
// Each is left alone for a minute of its own clock, then tapped:
// - the ambush's banner (tower_popins.dart);
// - a floor's arrival with no weather in it (a plain floor shows no band)
//   (tower_arrival.dart; the weather's is qa_tower_arrival_stays_test.dart);
// - the line at the top of the Tower: a clan's standing, a fight taken up
//   again (tower_offer_view.dart's showTowerStandingToast);
// - in a fight, the ground's omen and a giant's new phase. These never take
//   the player's tap: the next tap anywhere closes them and still does its
//   own work (here, Roll).
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_floor_effects.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/fight_screen.dart'
    show simpleFightPage;
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/screens/tower/tower_arrival.dart';
import 'package:narrative_data_app/screens/tower/tower_offer_view.dart'
    show showTowerStandingToast;
import 'package:narrative_data_app/screens/tower/tower_popins.dart';

import 'package:narrative_data_app/widgets/tap_notice.dart'
    show noticesWaitForTap;

import 'support/fight_stills.dart';
import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';

const _elite = TowerFloorEffect(
    kind: TowerFloorEffectKind.elite,
    nameKey: 'tower_floor_elite',
    lineKey: 'tower_arrival_elite_line',
    red: true);

void main() {
  // As the app plays them (the tests' own default closes them).
  setUp(() => noticesWaitForTap = towerArrivalWeatherStays = true);
  tearDown(() {
    noticesWaitForTap = true;
    towerArrivalWeatherStays = false;
  });

  Future<void> show(WidgetTester tester, Widget child) async {
    await tester.runAsync(loadAppFonts);
    mockTts();
    SharedPreferences.setMockInitialValues({'tutorial_enabled': false});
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

  test('the game itself waits: only the tests turn the switch off', () {
    final source = File('lib/widgets/tap_notice.dart').readAsStringSync();
    expect(source, contains('bool noticesWaitForTap = true;'));
    final off = [
      for (final f in Directory('lib').listSync(recursive: true))
        if (f is File &&
            f.path.endsWith('.dart') &&
            RegExp(r'noticesWaitForTap\s*=\s*false')
                .hasMatch(f.readAsStringSync()))
          f.path,
    ];
    expect(off, isEmpty);
  });

  testWidgets('the ambush banner', (tester) async {
    var closed = 0;
    await show(tester, TowerAmbushBanner(onClose: () => closed++));
    await waits(tester, find.byKey(const Key('tower_ambush_banner')),
        'the ambush banner',
        closed: () => closed);
  });

  for (final (name, effects) in [
    ('an Elite floor\'s arrival', const [_elite]),
  ]) {
    testWidgets(name, (tester) async {
      var closed = 0;
      await show(tester,
          TowerArrival(floor: 7, effects: effects, onClose: () => closed++));
      await waits(tester, find.byKey(const Key('tower_arrival')), name,
          closed: () => closed);
    });
  }

  // A plain floor says nothing: no band at all (the manager's call, 551), so
  // nothing stays to be tapped away.
  testWidgets('a plain floor shows no band', (tester) async {
    var closed = 0;
    await show(tester,
        TowerArrival(floor: 7, effects: const [], onClose: () => closed++));
    expect(find.byKey(const Key('tower_arrival')), findsNothing);
    expect(closed, 1);
  });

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

  /// [shown] in a fight that waits for Roll: there after a minute, gone at a
  /// tap on Roll, and the die thrown by that same tap.
  Future<void> lets(Scene scene, Finder shown, String what) async {
    final tester = scene.tester;
    expect(await scene.until(() => shown.evaluate().isNotEmpty), isTrue,
        reason: '$what: shown');
    await scene.until(() => scene.page.canRoll);
    for (var i = 1; i <= 60; i++) {
      await tester.pump(const Duration(seconds: 1));
      expect(shown, findsOneWidget, reason: '$what gone by itself in $i s');
    }
    final roll = find.text('Roll Dice');
    await tester.tapAt(tester.getCenter(roll));
    await scene.tick(20);
    expect(shown, findsNothing, reason: '$what: a tap closes it');
    expect(await scene.until(() => scene.page.canConfirm), isTrue,
        reason: '$what: the tap that closed it threw the die too');
  }

  Future<Scene> fight(WidgetTester tester, Still still,
      {bool simple = true}) async {
    await tester.runAsync(loadAppFonts);
    rootBundle.clear();
    InkSprites.reset();
    final was = simpleFightPage;
    simpleFightPage = simple;
    addTearDown(() => simpleFightPage = was);
    return openStill(tester, still, AppLanguage.en, '',
        size: const Size(384, 832));
  }

  testWidgets('the ground\'s omen in a fight', (tester) async {
    final scene = await fight(
        tester,
        Still('omen', (_) async {},
            faces: [attack()],
            foes: [('harbor_rat', foe('harbor_rat', health: 200))],
            anomaly: 'earth_break'),
        // The story's fight page: the Tower's says it by a sign in its corner.
        simple: false);
    await lets(scene, find.byKey(const Key('anomaly_toast_omen')), 'the omen');
  }, timeout: const Timeout(Duration(minutes: 2)));

  testWidgets('a giant\'s new phase', (tester) async {
    final scene = await fight(
        tester,
        Still('phase', (_) async {}, floor: 20, faces: [
          attack('None', 260)
        ], foes: [
          ('tower_lantern_giant', foe('tower_lantern_giant', health: 300))
        ]));
    await scene.roll();
    await scene.confirm();
    await lets(
        scene, find.byKey(const Key('colossus_phase_word')), 'the phase');
  }, timeout: const Timeout(Duration(minutes: 2)));
}
