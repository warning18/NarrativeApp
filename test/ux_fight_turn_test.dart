// The Tower's fight turn, slower and thrown (v2.10.184, the user's "build as
// drawn", docs/ux-shots/round-fight-turn): the foes' dice are thrown first
// (in an ambush too), each foe then acts alone in about 1.95 s, the number pops
// before the health bar moves, and the effects land on the figures.
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart' show setEquals;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/main.dart';
import 'package:narrative_data_app/providers/fight_random_provider.dart';
import 'package:narrative_data_app/providers/combat_settings_provider.dart'
    show DiceSpeed;
import 'package:narrative_data_app/screens/fight_screen.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/widgets/fight_figures.dart';
import 'package:narrative_data_app/widgets/foe_die.dart' show FoeDieGlyph;
import 'package:narrative_data_app/widgets/foe_die_throw.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';

import 'support/fight_page_driver.dart';
import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/todays_fight_page.dart';
import 'support/tower_data.dart';
import 'support/tower_old_rules.dart';
import 'support/old_pace.dart';
import 'support/tower_foes_turn.dart';

void main() {
  useOldPace();
  // Written with the rules of v2.10.200 off (test/support/tower_old_rules.dart).
  towerPinRulesOff();
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
  });

  test('a foe takes about 1.95 s', () {
    expect(
      foeActGlowMs + foeActBlowMs + foeActPauseMs,
      1950,
      reason: 'lit .35, flight .30, number .45, bar .40, beat .45',
    );
    expect(foeActBlowMs, foeFlightMs + foeNumberMs + foeBarMs);
    expect(foeThrowBannerMs + foeThrowTumbleMs + foeThrowReadMs, 1950);
    // Your own action alone: glow .30, flight .35, number .45, bar .40, beat
    // .40.
    expect(playerActMs, 1900);
    expect(
      playerActGlowMs + playerFlightMs + playerNumberMs,
      1100,
      reason: 'the bar moves 1.1 s after the action starts',
    );
    expect(foeBeatTime(1950, speed: DiceSpeed.normal).inMilliseconds, 1950);
    // The Dice speed divides it.
    expect(foeBeatTime(1950, speed: DiceSpeed.quad).inMilliseconds, 487);
  });

  Future<void> openFight(
    WidgetTester tester,
    TowerRun run, {
    bool tapEnter = true,
    bool tapLate = false,
  }) async {
    await tester.runAsync(loadAppFonts);
    mockTts();
    SharedPreferences.setMockInitialValues({
      towerRunPrefsKey: jsonEncode(run.toJson()),
      'tutorial_enabled': false,
      'tower_arrival_seen': '${run.seed}:${run.floor}',
    });
    usePhone(tester, const Size(412, 860));
    // The fight's dice and dodges seeded: the foe's blow lands the same way
    // each run.
    await tester.pumpWidget(
      ProviderScope(
        overrides: [fightRandomProvider.overrideWithValue(() => Random(7))],
        child: const MyApp(),
      ),
    );
    Future<void> settle([int n = 8]) =>
        settleRounds(tester, rounds: n, realMs: 40);
    await settle(10);
    final c = ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    );
    await tester.runAsync(
      () => c.read(appLanguageProvider.notifier).setLanguage(AppLanguage.en),
    );
    await settle(6);
    Future<void> tapKey(String k, {bool light = false}) async {
      final f = find.byKey(Key(k));
      await tester.ensureVisible(f.first);
      await tester.pump();
      await tester.tap(f.first);
      // The last tap opens the fight: its throw is watched from the first
      // frame, so only real time passes (the data loads), almost no fake time.
      if (light) {
        await settleRounds(tester, rounds: 6, realMs: 60, frameMs: 10);
      } else {
        await settle(10);
      }
    }

    await tapKey('menu_tower');
    await tapKey('tower_continue');
    await tapKey('tower_fight', light: !tapEnter);
    if (tapEnter) await settle(12);
    if (tapLate) {
      // Since v2.10.522 the fight opens by itself: its first frames are the
      // foes' turn.
      bool begun() =>
          find.byKey(const Key('foe_dice_tray')).evaluate().isNotEmpty ||
          find.byKey(const Key('foe_turn_banner')).evaluate().isNotEmpty;
      for (var i = 0; i < 100 && !begun(); i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 30)),
        );
        await tester.pump(const Duration(milliseconds: 20));
      }
    }
  }

  /// An ambush floor: the early floors of a rules-5 climb.
  TowerRun ambushRun() {
    final data = towerDataFromAssets();
    for (var seed = 5; seed < 200; seed++) {
      // Rules 21: the early floors a forced ambush (none from rules 22).
      final run = towerStart(
        seed: seed,
        raceId: 'human',
        professionId: 'warrior',
        rules: 21,
        data: data,
      );
      if (towerFloorOf(run, data).ambush) return run;
    }
    throw StateError('no ambush floor');
  }

  /// The health numbers on the bars ("12 / 14"), as a set.
  Set<String> barTexts() => {
    for (final e
        in find
            .byWidgetPredicate(
              (w) => w is Text && RegExp(r'^\d+ / \d+$').hasMatch(w.data ?? ''),
            )
            .evaluate())
      (e.widget as Text).data!,
  };

  // The foes' dice thrown across the board and the drawn figures: today's
  // page only (the Tower's own has neither, UX-2, 24 December 2026).
  group('today\'s page', () {
    pinTodaysFightPage();
    testWidgets('an ambush opens with the foes\' throw; the foe acts about 1.5 s, and '
        'its number pops before the bar moves', (tester) async {
      // Enter battle is tapped as the first frame of the fight opens: the ambush's
      // throw is watched from there.
      await openFight(tester, ambushRun(), tapEnter: false, tapLate: true);
      // The throw plays at once, banner first (no blow lands before it).
      var tray = false, banner = false;
      for (var i = 0; i < 300 && !tray; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 30)),
        );
        await tester.pump(const Duration(milliseconds: 50));
        tray = find.byKey(const Key('foe_dice_tray')).evaluate().isNotEmpty;
        banner |= find
            .byKey(const Key('foe_turn_banner'))
            .evaluate()
            .isNotEmpty;
      }
      expect(tray, isTrue, reason: 'the throw plays in an ambush too');
      expect(banner, isTrue);
      // The dice are thrown across the board, not set in a tray: once thrown
      // a die is on the move, then at rest inside the board.
      expect(find.byType(FoeDieThrow), findsOneWidget);
      final throwBox = tester.getRect(find.byType(FoeDieThrow));
      Rect? firstSeen, lastSeen;
      for (var i = 0; i < 40; i++) {
        await tester.pump(const Duration(milliseconds: 50));
        final dice = find.descendant(
          of: find.byType(FoeDieThrow),
          matching: find.byType(FoeDieGlyph),
        );
        if (dice.evaluate().isEmpty) continue;
        final r = tester.getRect(dice.first);
        firstSeen ??= r;
        lastSeen = r;
      }
      expect(firstSeen, isNotNull);
      expect(lastSeen, isNotNull);
      expect(
        firstSeen!.center,
        isNot(lastSeen!.center),
        reason: 'the die travelled across the board',
      );
      expect(
        throwBox.inflate(2).contains(lastSeen.center),
        isTrue,
        reason: 'and landed inside it',
      );
      // The throw (banner, tumble, read: about 1.95 s), then the foe acts: its
      // ring is lit 0.35 s before the blow, the number pops at the figure and
      // only then (about 0.75 s on) the bar moves.
      bool ringed() => find
          .byWidgetPredicate(
            (w) =>
                w.key is ValueKey<String> &&
                (w.key! as ValueKey<String>).value.startsWith(
                  'foe_die_acting_',
                ),
          )
          .evaluate()
          .isNotEmpty;
      var guard = 0;
      while (!ringed() && guard++ < 200) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(ringed(), isTrue, reason: 'the foe acts after the throw');
      final before = barTexts();
      var sinceRing = 0, barMoved = -1, ringGone = -1;
      for (var i = 0; i < 160 && ringGone < 0; i++) {
        await tester.pump(const Duration(milliseconds: 50));
        sinceRing += 50;
        if (barMoved < 0 && !setEquals(barTexts(), before)) {
          barMoved = sinceRing;
        }
        if (!ringed()) ringGone = sinceRing;
      }
      expect(
        barMoved,
        greaterThanOrEqualTo(900),
        reason: 'the bar moves after the number, not with the blow',
      );
      expect(barMoved, lessThanOrEqualTo(1400));
      expect(
        ringGone,
        inInclusiveRange(1350, 1700),
        reason:
            'lit 0.35 s, then the blow 1.15 s: about 1.5 s for the last foe',
      );
      expect(find.byType(FightScreen), findsOneWidget);
      // Leave no timer pending.
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('the effects have the figures to land on (the Tower panels)', (
      tester,
    ) async {
      await openFight(tester, ambushRun());
      for (var i = 0; i < 300; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 30)),
        );
        await tester.pump(const Duration(milliseconds: 50));
        if (find.byType(FightFigures).evaluate().length >= 2) break;
      }
      final figures = tester
          .widgetList<FightFigures>(find.byType(FightFigures))
          .toList();
      expect(figures, isNotEmpty);
      for (final f in figures) {
        for (final k in [...?f.allyKeys, ...?f.foeKeys]) {
          expect(
            k.currentContext,
            isNotNull,
            reason: 'a figure the effects can find',
          );
        }
      }
      await tester.pumpWidget(const SizedBox());
    });
  });

  testWidgets(
    'no roll until the foes\' turn is over: an ambush ignores the Roll '
    'button from the throw to the last bar',
    (tester) async {
      await openFight(tester, ambushRun());
      FoesFight page() => FoesFight(tester);
      bool tray() =>
          find.byKey(const Key('foe_dice_tray')).evaluate().isNotEmpty ||
          find.byKey(const Key('simple_foe_turn')).evaluate().isNotEmpty;
      bool ring() => find
          .byWidgetPredicate(
            (w) =>
                w.key is ValueKey<String> &&
                (w.key! as ValueKey<String>).value.startsWith(
                  'foe_die_acting_',
                ),
          )
          .evaluate()
          .isNotEmpty;
      // The ambush (the throw, then each foe's blow) and the round after it
      // (its own throw): no hand starts while the foes' banner or a lit chip
      // is up.
      var sawThrow = false, checked = 0;
      for (var i = 0; i < 500; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump(const Duration(milliseconds: 50));
        final busy = tray() || ring();
        if (tray()) sawThrow = true;
        if (!busy || page().rollButton.evaluate().isEmpty) continue;
        checked++;
        expect(
          FoesFight.enabled(page().rollButton),
          isFalse,
          reason: 'the Roll button is off while the foes throw and strike',
        );
      }
      expect(sawThrow, isTrue);
      expect(checked, greaterThan(5));
      // The turn over, the hand is the player's again.
      for (var i = 0; i < 100; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump(const Duration(milliseconds: 50));
      }
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'once the first roll is on its way the Roll button stays off until '
    'Reroll and Confirm appear (the landing beat spends no reroll)',
    (tester) async {
      await openFight(tester, ambushRun());
      FoesFight page() => FoesFight(tester);
      bool confirm() => FightPageDriver.of(tester).canConfirm;
      var started = false;
      for (var i = 0; i < 700 && !confirm(); i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        final enabled = FoesFight.enabled(page().rollButton);
        if (enabled) {
          // The hand is tapped as soon as it can be, as an impatient player
          // would; nothing may be enabled again before Confirm shows.
          expect(
            started,
            isFalse,
            reason: 'Roll is enabled again in the landing beat',
          );
          await tester.tap(page().rollButton, warnIfMissed: false);
          started = true;
        }
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(started, isTrue);
      expect(confirm(), isTrue, reason: 'the first roll landed');
      // Three rolls a round: after the first, two rerolls are left.
      expect(FightPageDriver.of(tester).said(), contains('Reroll (2)'));
      await tester.pumpWidget(const SizedBox());
    },
  );
}
