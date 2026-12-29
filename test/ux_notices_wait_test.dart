// The user on 2.10.548 (floor 8, a door step): "An 'armored' popin appeared
// and disappeared too quickly. All popins should disappear by tapping again,
// no timed one please." In the game the notices of the Tower, the Descent and
// the fight wait for a tap (noticesWaitForTap, off in the other tests): the
// floor's pop-in, the ambush, the standing toast (in line, the tap going on),
// the centred notice, the tips.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_floor_effects.dart';
import 'package:narrative_data_app/data/tower/tower_events.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/screens/tower/tower_arrival.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/screens/tower/tower_check_roll.dart';
import 'package:narrative_data_app/screens/tower/tower_fuse_moment.dart';
import 'package:narrative_data_app/screens/tower/tower_offer_view.dart'
    show showTowerStandingToast;
import 'package:narrative_data_app/screens/tower/tower_popins.dart';
import 'package:narrative_data_app/theme/stitched_ink.dart';
import 'package:narrative_data_app/widgets/immersive_notice.dart';
import 'package:narrative_data_app/widgets/tap_notice.dart';

import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/fight_screen.dart'
    show simpleFightPage;

import 'support/fight_stills.dart';
import 'support/fonts.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';
import 'support/tower_screens_152.dart';

const _armoured = TowerFloorEffect(
    kind: TowerFloorEffectKind.heat,
    nameKey: 'affix_armored',
    lineKey: 'affix_armored_desc',
    red: true);

void main() {
  setUp(() {
    // As in the game (both are off in the other tests).
    noticesWaitForTap = true;
    towerArrivalWeatherStays = true;
    SharedPreferences.setMockInitialValues({});
  });
  tearDown(() {
    noticesWaitForTap = true;
    towerArrivalWeatherStays = false;
  });

  Future<void> page(WidgetTester tester, Widget over,
      {VoidCallback? under}) async {
    usePhone(tester, const Size(384, 832));
    await tester.pumpWidget(ProviderScope(
        child: MaterialApp(
            home: Scaffold(
                body: Stack(children: [
      Positioned.fill(
          child: Center(
              child: TextButton(
                  key: const Key('under'),
                  onPressed: under,
                  child: const Text('door')))),
      Positioned.fill(child: over),
    ])))));
    await tester.pump(const Duration(milliseconds: 400));
  }

  testWidgets('the Armoured pop-in stays until a tap, which picks no door',
      (tester) async {
    var closed = false, door = false;
    await page(
        tester,
        TowerArrival(
            floor: 8, effects: const [_armoured], onClose: () => closed = true),
        under: () => door = true);
    // Far past its old 1.5 s.
    await tester.pump(const Duration(seconds: 30));
    expect(find.byKey(const Key('tower_arrival')), findsOneWidget);
    expect(closed, isFalse);
    await tester.tapAt(tester.getCenter(find.byKey(const Key('under'))));
    await tester.pump(const Duration(seconds: 1));
    expect(closed, isTrue);
    expect(door, isFalse, reason: 'the closing tap goes no further');
  });

  testWidgets('a floor with nothing to say has no band', (tester) async {
    var closed = false;
    await page(
        tester,
        TowerArrival(
            floor: 3, effects: const [], onClose: () => closed = true));
    expect(find.byKey(const Key('tower_arrival')), findsNothing);
    expect(closed, isTrue, reason: 'it closes at once, nothing waits');
  });

  testWidgets(
      'a plain floor whose dice cannot be read: the hint alone, waiting',
      (tester) async {
    var closed = false;
    await page(
        tester,
        TowerArrival(
            floor: 2,
            effects: const [],
            dicePerceptionHint: true,
            onClose: () => closed = true));
    await tester.pump(const Duration(seconds: 30));
    expect(find.byKey(const Key('tower_arrival_hint_only')), findsOneWidget);
    expect(find.byKey(const Key('tower_arrival_banner')), findsNothing,
        reason: 'no "Floor N" band');
    expect(closed, isFalse);
    await tester.tapAt(const Offset(20, 700));
    await tester.pump(const Duration(seconds: 1));
    expect(closed, isTrue);
  });

  testWidgets('the d20\'s verdict waits, says so, and one tap goes on',
      (tester) async {
    var done = false;
    usePhone(tester, const Size(384, 832));
    await tester.pumpWidget(ProviderScope(
        child: MaterialApp(
            home: MediaQuery(
                // Reduce Motion: the die is set down at once.
                data: const MediaQueryData(
                    size: Size(384, 832), disableAnimations: true),
                child: Scaffold(
                    body: TowerCheckRoll(
                        result: const TowerEventResult(
                            kind: TowerEventKind.test,
                            roll: 14,
                            total: 16,
                            ability: 'strength',
                            modifier: 2,
                            dc: 12,
                            passed: true,
                            from: 3,
                            to: 4),
                        ambush: false,
                        onDone: () => done = true))))));
    await tester.pump(const Duration(milliseconds: 400));
    // A minute alone: the verdict is there, and says a tap closes it.
    await tester.pump(const Duration(minutes: 1));
    expect(find.byKey(const Key('tower_check_verdict')), findsOneWidget);
    expect(find.byKey(const Key('tower_check_tap')), findsOneWidget);
    expect(done, isFalse);
    await tester.tap(find.byKey(const Key('tower_check_verdict')));
    await tester.pump(const Duration(seconds: 1));
    expect(done, isTrue);
  });

  testWidgets('the fused card waits, says so, and one tap closes it',
      (tester) async {
    await tester.runAsync(loadAppFonts);
    final data = towerDataFromAssets();
    final run = towerStart(
        seed: 5,
        raceId: 'human',
        professionId: 'warrior',
        rules: 7,
        data: data);
    final recipe = (data.merges.keys.toList()..sort()).first;
    usePhone(tester, const Size(384, 832));
    await tester.pumpWidget(ProviderScope(
        child: MaterialApp(
            home: Scaffold(
                body: Consumer(
                    builder: (context, ref, _) => Center(
                        child: TextButton(
                            key: const Key('go'),
                            onPressed: () => towerShowFuseMoment(
                                context, ref, run, data, recipe),
                            child: const Text('go'))))))));
    await tester.tap(find.byKey(const Key('go')));
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    // A minute alone: the new card stands, and says a tap closes it.
    await tester.pump(const Duration(minutes: 1));
    expect(find.byKey(const Key('tower_fuse_result')), findsOneWidget);
    expect(find.byKey(const Key('tower_fuse_tap')), findsOneWidget);
    await tester.tap(find.byKey(const Key('tower_fuse_tap')));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byKey(const Key('tower_fuse_result')), findsNothing);
  });

  testWidgets('the ambush waits for its tap', (tester) async {
    var closed = false;
    await page(tester, TowerAmbushBanner(onClose: () => closed = true));
    await tester.pump(towerAmbushBannerStay * 10);
    expect(closed, isFalse);
    await tester.tap(find.byKey(const Key('tower_ambush_banner')));
    await tester.pump();
    expect(closed, isTrue);
  });

  testWidgets('standing toasts wait in line; each tap goes on', (tester) async {
    var taps = 0;
    await page(tester, const SizedBox.shrink(), under: () => taps++);
    final context = tester.element(find.byKey(const Key('under')));
    showTowerStandingToast(context, 'first');
    showTowerStandingToast(context, 'second');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(seconds: 20));
    expect(find.text('first'), findsOneWidget);
    expect(find.text('second'), findsNothing);
    await tester.tap(find.byKey(const Key('under')));
    await tester.pump(const Duration(seconds: 1));
    expect(taps, 1, reason: 'the tap went on to the button');
    expect(find.text('first'), findsNothing);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('second'), findsOneWidget);
    await tester.tap(find.byKey(const Key('under')));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('second'), findsNothing);
    expect(taps, 2);
  });

  testWidgets('the centred notice stays until a tap on it', (tester) async {
    await page(tester, const SizedBox.shrink());
    final context = tester.element(find.byKey(const Key('under')));
    unawaited(showImmersiveNotice(context,
        message: 'The way down is shut.',
        duration: noticeStay(const Duration(milliseconds: 2200))));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(seconds: 30));
    expect(find.text('The way down is shut.'), findsOneWidget);
    await tester.tap(find.byKey(const Key('immersive_notice_tap')));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('The way down is shut.'), findsNothing);
  });

  testWidgets('at most two toasts wait; the oldest waiting goes',
      (tester) async {
    await page(tester, const SizedBox.shrink());
    final context = tester.element(find.byKey(const Key('under')));
    for (final t in ['one', 'two', 'three', 'four']) {
      showTowerStandingToast(context, t);
    }
    final seen = <String>[];
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 300));
      for (final t in ['one', 'two', 'three', 'four']) {
        if (find.text(t).evaluate().isNotEmpty) seen.add(t);
      }
      await tester.tap(find.byKey(const Key('under')));
      await tester.pump(const Duration(seconds: 1));
    }
    expect(seen, ['one', 'three', 'four']);
  });

  testWidgets('the potion stays armed until the next tap', (tester) async {
    await tester.runAsync(loadAppFonts);
    rootBundle.clear();
    InkSprites.reset();
    final was = simpleFightPage;
    simpleFightPage = true;
    addTearDown(() => simpleFightPage = was);
    final base = climb152(1, calling: 'mage');
    final max = towerHeroOf(base, data152).maxHealth;
    await openStillRun(
        tester,
        'potion',
        base.copyWith(health: (max * 0.4).round(), potions: 2),
        AppLanguage.en,
        '');
    await settleRounds(tester, rounds: 20, realMs: 60);
    final potion = find.byKey(const Key('simple_potion'));
    final hint = find.byKey(const Key('simple_potion_hint'));
    // Armed: it says what it gives, far past its old five seconds.
    await tester.tap(potion);
    await tester.pump();
    expect(hint, findsOneWidget);
    await tester.pump(const Duration(seconds: 30));
    expect(hint, findsOneWidget);
    // A tap on the potion drinks: the line goes (a tap on a potion not armed
    // would arm it and show the line).
    await tester.tap(potion);
    await tester.pump();
    await tester.pump();
    expect(hint, findsNothing);
    // Armed again, a tap elsewhere lets it go.
    await tester.tap(potion);
    await tester.pump();
    expect(hint, findsOneWidget);
    await tester.tapAt(const Offset(20, 300));
    await tester.pump();
    await tester.pump();
    expect(hint, findsNothing);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  }, timeout: const Timeout(Duration(minutes: 2)));

  test('a tip stays until a tap in the game, Flutter\'s pace in the tests', () {
    final theme = buildAppTheme(const ColorScheme.dark());
    expect(theme.tooltipTheme.showDuration, const Duration(days: 1));
    noticesWaitForTap = false;
    expect(buildAppTheme(const ColorScheme.dark()).tooltipTheme.showDuration,
        const Duration(milliseconds: 1500));
    noticesWaitForTap = true;
  });
}
