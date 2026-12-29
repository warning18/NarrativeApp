// The Tower's tutorial, skipped (the user's feedback of 28 December 2026:
// "the tutorial once skipped at the beginning still appear after the first
// tuto fight"). A skip, at the offer or in the middle of the practice, is for
// good and for every calling: no offer, no "again?", no line of Vica's, no
// gold ring, no how-to line, in the Tower and the Green Descent, after a
// restart too. What the climb opens still opens. A practice played to its end
// keeps Vica's tips; Settings brings it all back; Settings' Tutorials off
// keeps it all away. A save from before, with a practice offered and a climb
// begun, counts as skipped. Played through the real app, with its controls: the same
// pages without a skip do speak.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/descent_map.dart';
import 'package:narrative_data_app/data/tower/tower_begin.dart';
import 'package:narrative_data_app/data/tower/tower_descent.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/l10n/app_strings.dart';
import 'package:narrative_data_app/main.dart';
import 'package:narrative_data_app/providers/combat_settings_provider.dart';
import 'package:narrative_data_app/providers/tutorial_provider.dart';
import 'package:narrative_data_app/screens/fight_screen.dart';
import 'package:narrative_data_app/screens/settings_screen.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/screens/tower/tower_bonfire.dart';
import 'package:narrative_data_app/screens/tower/tower_discovery.dart';
import 'package:narrative_data_app/screens/tower/tower_fire_bare.dart';
import 'package:narrative_data_app/tutorial/practice_fight.dart';
import 'package:narrative_data_app/widgets/tap_notice.dart'
    show noticesWaitForTap;

import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/settings_fold.dart';
import 'support/tower_screens_152.dart';
import 'support/tower_panel.dart';

/// What a saved skip looks like after a restart.
const _skipped = <String, Object>{
  'tutorial_seen_topics': [
    'tip:$practiceMuteTip',
    'tip:$towerLessonsSkippedTip',
  ],
};

void main() {
  // The notices close by themselves here, as before 2.10.551 (QA's choice B).
  setUp(() => noticesWaitForTap = false);
  setUp(towerDoorWithoutHero);
  tearDown(() => noticesWaitForTap = true);
  late WidgetTester t;
  final heard = <String>{};

  /// Every tutorial thing on the screen now.
  void listen() {
    for (final e in find.byWidgetPredicate((w) {
      if (w is TowerHintRing) return true;
      final k = w.key;
      return k is ValueKey<String> &&
          (const {
                'practice_offer',
                'tower_inventory_hint',
                'tower_card_hint',
                'simple_hurry_hint',
                'simple_aim_hint',
              }.contains(k.value) ||
              k.value.startsWith('tower_reveal_') ||
              k.value.startsWith('fight_tip_') ||
              k.value.startsWith('practice_step_'));
    }).evaluate()) {
      final k = e.widget.key;
      heard.add(k is ValueKey<String> ? k.value : 'ring');
    }
  }

  Future<void> settle([int n = 6]) async {
    for (var i = 0; i < n; i++) {
      await settleRounds(t, rounds: 1);
      listen();
    }
  }

  bool has(String k) => find.byKey(Key(k)).evaluate().isNotEmpty;

  Future<void> tap(String k, [int n = 8]) async {
    for (var i = 0; i < 20 && !has(k); i++) {
      await settle(1);
    }
    expect(has(k), isTrue, reason: 'no "$k" on the screen');
    await t.ensureVisible(find.byKey(Key(k)).first);
    await t.pump();
    await t.tap(find.byKey(Key(k)).first, warnIfMissed: false);
    await settle(n);
  }

  /// The app opened on what is saved (a restart), its tours as in the game.
  Future<ProviderContainer> open() async {
    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(ProviderScope(overrides: [
      tutorialAutoShowProvider.overrideWithValue(true),
    ], child: const MyApp()));
    await settle(12);
    heard.clear();
    return ProviderScope.containerOf(t.element(find.byType(MaterialApp)));
  }

  Future<ProviderContainer> begin(WidgetTester tester,
      [Map<String, Object> prefs = const {}]) async {
    t = tester;
    mockTts();
    await t.runAsync(loadAppFonts);
    SharedPreferences.setMockInitialValues({
      'combat_dice_speed': 'quad',
      'app_language': 'en',
      ...prefs,
    });
    usePhone(t, const Size(384, 832), bars: (24, 48));
    return open();
  }

  /// The menu, the hero's creation with [calling], and Climb.
  Future<void> newClimb(String calling) async {
    await tap('menu_tower');
    // With a last hero kept (2.10.555), Climb begins with him: another is
    // picked from "Change hero" first, and Climb comes last.
    await settle(8);
    final kept = has('tower_change_hero');
    await tap(kept ? 'tower_change_hero' : 'tower_climb');
    // The second time, the creation opens on the last hero, whole.
    if (has('rp_doll_choose')) {
      await tap('rp_doll_choose');
    } else {
      await t.tap(find.textContaining('CALLING').first);
      await settle(4);
    }
    await tap('rp_calling_tile_$calling');
    if (has('rp_doll_choose')) await tap('rp_doll_choose');
    await tap('rp_start');
    if (kept) await tap('tower_climb');
  }

  /// The app closed on a climb, and that climb forgotten.
  Future<void> restartWithNoClimb() async {
    final prefs = await SharedPreferences.getInstance();
    for (final k in prefs.getKeys().toList()) {
      if (k.startsWith('tower_run')) await prefs.remove(k);
    }
    await open();
  }

  Future<void> away() async {
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 6));
  }

  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
    heard.clear();
    towerDiscoveryOn = true;
    towerBonfireOn = true;
    towerLessonsFollowSwitch = true;
  });
  tearDown(() {
    towerDiscoveryOn = false;
    towerBonfireOn = false;
    towerLessonsFollowSwitch = false;
  });

  for (final (midway, back) in [
    (false, false),
    (false, true),
    (true, false),
    (true, true)
  ]) {
    final by = back ? 'the phone\'s Back' : 'Skip';
    testWidgets(
        midway
            ? 'the practice left midway by $by: nothing more is taught'
            : 'the offer refused by $by: nothing more is taught',
        (tester) async {
      await begin(tester);
      await newClimb('warrior');
      expect(heard, contains('practice_offer'));
      if (midway) {
        await tap('practice_offer_yes', 20);
        expect(heard, contains('practice_step_practice_intro'));
        await settle(10);
        if (back) {
          await t.binding.handlePopRoute();
        } else {
          await t.tap(find.text(trFor(AppLanguage.en, 'practice_skip')).first);
        }
        for (var i = 0; i < 20 && practiceSignals != null; i++) {
          await settle(1);
        }
        expect(practiceSignals, isNull, reason: '$by leaves the practice');
      } else {
        if (back) {
          await t.binding.handlePopRoute();
        } else {
          await t.tap(find.byKey(const Key('practice_offer_no')));
        }
        await t.pump();
        heard.clear();
      }
      // Off the closing page, then the climb's first landing and its fight.
      for (var i = 0; i < 4; i++) {
        await t.pump(const Duration(milliseconds: 500));
      }
      heard.clear();
      await settle(16);
      expect(has('tower_foe_banner'), isTrue, reason: 'the first landing');
      expect(heard, isEmpty, reason: 'the first landing');
      for (final k in ['tower_arrival_ok', 'tower_arrival_tap']) {
        if (has(k)) await tap(k);
      }
      for (var i = 0;
          i < 4 && find.byType(FightScreen).evaluate().isEmpty;
          i++) {
        await tap('tower_foe_banner', 10);
      }
      expect(find.byType(FightScreen), findsOneWidget);
      for (var i = 0; i < 12; i++) {
        for (final k in ['confirm_roll_button', 'roll_dice_button']) {
          final b = find.text(trFor(AppLanguage.en, k));
          if (b.evaluate().isEmpty) continue;
          await t.tap(b.first, warnIfMissed: false);
          break;
        }
        await settle(2);
      }
      expect(heard, isEmpty, reason: 'the first fight');

      // The app closed and opened: another calling, then the same one.
      for (final calling in ['mage', 'warrior']) {
        await restartWithNoClimb();
        await newClimb(calling);
        await settle(16);
        expect(has('tower_foe_banner'), isTrue, reason: calling);
        expect(heard, isEmpty, reason: 'a new climb, $calling');
      }
      await away();
    });
  }

  testWidgets('a practice played to its end keeps Vica\'s tips',
      (tester) async {
    final container = await begin(tester);
    await newClimb('warrior');
    await tap('practice_offer_yes', 20);
    // The dummy falls: the coach goes to its last word, the way out.
    practiceSignals!.fightWon();
    await settle(6);
    await t.tap(find.text(trFor(AppLanguage.en, 'practice_end')).last,
        warnIfMissed: false);
    heard.clear();
    await settle(20);
    expect(has('tower_foe_banner'), isTrue);
    expect(heard, contains('tower_reveal_flag'));
    expect(container.read(towerLessonsProvider), isTrue);
    await away();
  });

  // The pages after the first fight, where the user met the tutorial again.
  TowerRun offer() {
    final run = climb152(1);
    final full = run.copyWith(health: towerHeroOf(run, data152).maxHealth);
    return towerAfterFight(full, data152, won: true, healthLeft: full.health);
  }

  TowerRun descent() {
    final run = towerBeginRun(
        seed: 1,
        raceId: 'human',
        professionId: 'ranger',
        progress: const TowerProgress(),
        data: data152,
        descent: true);
    final ways = descentWaysOf(run);
    return descentNeedsRoute(run)
        ? descentStep(
            run,
            ways
                .firstWhere((n) => n.kind == DescentNodeKind.fight,
                    orElse: () => ways.first)
                .id,
            data: data152)
        : run;
  }

  for (final (name, make) in <(String, TowerRun Function())>[
    ('the reward after the first fight', offer),
    ('the Tower\'s second floor', () => landing152(climb152(1), 1)),
    ('the Tower\'s fourth floor', () => landing152(climb152(1), 3)),
    ('the Descent', descent),
  ]) {
    testWidgets('$name: spoken without a skip, silent after one',
        (tester) async {
      for (final skip in [false, true]) {
        await begin(tester, {
          ...runPrefs152(make()),
          'tower_discovery_v1': '{"unlocked":[]}',
          if (skip) ..._skipped,
        });
        await tap('menu_tower');
        await tap('tower_continue', 20);
        // A pouch opened shows the first cards.
        if (has('tower_pouch_0')) await tap('tower_pouch_0', 16);
        if (skip) {
          expect(heard, isEmpty);
        } else {
          expect(heard, isNotEmpty, reason: 'the control');
        }
        // What the climb opens is open either way.
        final prefs = await SharedPreferences.getInstance();
        final met = prefs.getString('tower_discovery_v1')!;
        final floor = make().floor;
        if (floor >= 2) {
          expect(met, contains('"stats"'), reason: 'skip: $skip');
          expect(met, contains('"weather"'), reason: 'skip: $skip');
        }
        await away();
      }
    });
  }

  // Saves from before a skip was kept: they hold the practice's offers, not
  // whether it was skipped.
  const offered = <String, Object>{
    'tower_practice_played': ['warrior'],
  };

  testWidgets('an old save with a climb under way: nothing more is taught',
      (tester) async {
    await begin(tester, {
      ...offered,
      ...runPrefs152(landing152(climb152(1), 3)),
      'tower_discovery_v1': '{"unlocked":["flag"]}',
    });
    await tap('menu_tower');
    await tap('tower_continue', 20);
    expect(heard, isEmpty, reason: 'the climb under way');
    for (final calling in ['mage', 'warrior']) {
      await restartWithNoClimb();
      await newClimb(calling);
      await settle(16);
      expect(has('tower_foe_banner'), isTrue, reason: calling);
      expect(heard, isEmpty, reason: 'a new climb, $calling');
    }
    await away();
  });

  testWidgets('an old save: who knows the Tower, asked once', (tester) async {
    var container = await begin(tester, {
      ...offered,
      'tower_marks_v1': '{"runs":3,"marks":4}',
    });
    Future<(bool, bool)> taughtAsked() async {
      await t.runAsync(() => container.read(tutorialProvider.notifier).ready);
      return (
        container.read(towerLessonsProvider),
        !container.read(tutorialProvider).hasSeenTip(practiceMuteTip)
      );
    }

    expect(await taughtAsked(), (false, false), reason: 'climbs ended');
    // Settings brings it all back, and a restart does not take it away.
    await container.read(tutorialProvider.notifier).reset();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('tower_practice_played', ['warrior']);
    container = await open();
    expect(await taughtAsked(), (true, true), reason: 'after Settings');
    // No climb begun, or no practice offered: as new.
    for (final old in <Map<String, Object>>[
      offered,
      {...offered, 'tower_marks_v1': '{"runs":0}'},
      {'tower_marks_v1': '{"runs":3}'},
    ]) {
      await away();
      container = await begin(tester, old);
      expect(await taughtAsked(), (true, true), reason: '$old');
    }
    // A new player's first climbs in this version are no old save.
    await prefs.setStringList('tower_practice_played', ['warrior']);
    await prefs.setString('tower_marks_v1', '{"runs":3}');
    container = await open();
    expect(await taughtAsked(), (true, true), reason: 'a new player');
    await away();
  });

  testWidgets('Settings: "Show all tutorials again" brings all of it back',
      (tester) async {
    final container = await begin(tester, {
      ..._skipped,
      'tower_practice_played': ['warrior'],
      'tower_discovery_v1': '{"unlocked":["flag","stats","card_taken",'
          '"fire_bag","fire_sky","setback"]}',
      'tower_inventory_hint_seen': true,
      'fight_aim_hint_seen': true,
      'fight_hurry_hint_seen': true,
    });
    expect(container.read(towerLessonsProvider), isFalse);
    t
        .state<NavigatorState>(find.byType(Navigator).first)
        .push(MaterialPageRoute<void>(builder: (_) => const SettingsScreen()));
    await settle(8);
    final replay = find.text(trFor(AppLanguage.en, 'tutorial_replay_button'));
    await openSettingsFoldFor(t, replay);
    await t.ensureVisible(replay);
    await t.pump();
    await t.tap(replay);
    await settle(8);
    expect(container.read(towerLessonsProvider), isTrue);
    expect(await practiceOfferedCallings(), isEmpty,
        reason: 'each calling\'s first offer');
    final d = container.read(towerDiscoveryProvider);
    expect(d.pending, containsAll(['flag', 'stats']), reason: 'Vica\'s lines');
    expect(d.unlocked, {'flag', 'stats'},
        reason: 'the rings and how-to lines again; what opened stays open');
    expect(container.read(aimHintSeenProvider), isFalse);
    expect(container.read(hurryHintSeenProvider), isFalse);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('tower_inventory_hint_seen') ?? false, isFalse);
    // And after a restart, the offer is made.
    await restartWithNoClimb();
    await newClimb('warrior');
    expect(heard, contains('practice_offer'));
    await away();
  });

  testWidgets('Settings\' Tutorials off: no offer, no line', (tester) async {
    await begin(tester, {'tutorial_enabled': false});
    await newClimb('rogue');
    await settle(16);
    expect(has('tower_foe_banner'), isTrue);
    expect(heard, isEmpty);
    await away();
  });
}
