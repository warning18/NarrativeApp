// The Tower's climb screens (v1.848): the floor with its ladder, a fight
// played by a fake launcher, the cards after a win (take one, or none), the
// end of a run on a loss. The real fight is wired apart; here it is a stub.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/providers/player_session_provider.dart';
import 'package:narrative_data_app/screens/fight_screen.dart';
import 'package:narrative_data_app/screens/level_up_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_providers.dart';

import 'support/pump.dart';

Future<void> _settle(WidgetTester tester) =>
    settleRounds(tester, rounds: 40, realMs: 20);

/// The tables, read once: a second container asking the game data again
/// waits on the first one's load, so the tests hand them over.
TowerData? _data;

Future<ProviderContainer> _open(
  WidgetTester tester, {
  TowerFightLauncher? fight,
  Map<String, Object> prefs = const {},
}) async {
  SharedPreferences.resetStatic();
  SharedPreferences.setMockInitialValues(prefs);
  usePhone(tester, const Size(400, 1400));
  if (_data == null) {
    final first = ProviderContainer();
    _data = await tester.runAsync(() => first.read(towerDataProvider.future));
    for (var i = 0; i < 40 && _data == null; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
    }
  }
  final container = ProviderContainer(
    overrides: [
      if (fight != null) towerFightLauncherProvider.overrideWithValue(fight),
      towerDataProvider.overrideWith((ref) async => _data!),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const MaterialApp(home: TowerFloorScreen()),
    ),
  );
  await _settle(tester);
  return container;
}

/// A floor that gained a level opens the main game's Level Up screen before
/// the cards; most tests go past it.
Future<void> _pastLevelUp(WidgetTester tester) async {
  final screen = find.byType(LevelUpScreen);
  if (screen.evaluate().isEmpty) return;
  Navigator.of(tester.element(screen)).pop();
  await _settle(tester);
}

/// The floor's spoils sheet comes before its boon or oath; most tests take
/// it and go on.
Future<void> _takeSpoils(WidgetTester tester) async {
  final take = find.byKey(const Key('loot_sheet_take'));
  if (take.evaluate().isEmpty) return;
  await tester.ensureVisible(take);
  await tester.tap(take);
  await _settle(tester);
}

const _fresh = TowerRun(
  seed: 7,
  raceId: 'human',
  professionId: 'warrior',
  health: 20,
);

void main() {
  Map<String, Object> saved(TowerRun run) => {
        towerRunPrefsKey: jsonEncode(run.toJson()),
      };

  testWidgets(
    'the floor shows its ladder and foes; a boon floor offers cards, one is '
    'taken',
    (tester) async {
      await _open(
        tester,
        fight: (context, run, data) async =>
            TowerFightResult(won: true, healthLeft: run.health),
        // Floor 5: a boon (v1.860, a skill, a die and a spell).
        prefs: saved(_fresh.copyWith(floor: 5)),
      );
      expect(find.text('Floor 5 of 30'), findsOneWidget);
      expect(find.byKey(const Key('tower_ladder')), findsOneWidget);
      expect(find.byKey(const Key('tower_ladder_here')), findsOneWidget);

      await tester.tap(find.byKey(const Key('tower_fight')));
      await _settle(tester);
      expect(
        find.byType(LevelUpScreen),
        findsOneWidget,
        reason: 'floor 1 gains a level: its pick comes before the cards',
      );
      await _pastLevelUp(tester);
      expect(
        find.byKey(const Key('loot_sheet')),
        findsOneWidget,
        reason: 'the floor\'s spoils sheet comes before its boon',
      );
      expect(find.byKey(const Key('tower_cleared')), findsNothing);
      await _takeSpoils(tester);
      expect(find.byKey(const Key('tower_cleared')), findsOneWidget);
      expect(find.byKey(const Key('tower_card_0')), findsOneWidget);
      expect(find.byKey(const Key('tower_card_2')), findsOneWidget);

      // None is in hand until one is tapped: Take is off.
      expect(
        tester
            .widget<FilledButton>(find.byKey(const Key('tower_take')))
            .onPressed,
        isNull,
      );
      await tester.tap(find.byKey(const Key('tower_card_0')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('tower_take')));
      await tester.pump();
      // The pick counts at Confirm.
      await tester.tap(find.byKey(const Key('tower_confirm')));
      await _settle(tester);
      final run = (await TowerSave.open()).loadRun()!;
      expect(run.floor, 6);
      expect(run.status, TowerStatus.climbing);
      expect(run.taken.length, 1);
      expect(find.text('Floor 6 of 30'), findsOneWidget);
    },
  );

  testWidgets('leaving all the cards earns a mark and goes on', (tester) async {
    await _open(
      tester,
      fight: (context, run, data) async =>
          TowerFightResult(won: true, healthLeft: run.health),
      prefs: saved(_fresh),
    );
    await tester.tap(find.byKey(const Key('tower_fight')));
    await _settle(tester);
    await _pastLevelUp(tester);
    await _takeSpoils(tester);
    await tester.tap(find.byKey(const Key('tower_refuse')));
    await _settle(tester);
    final run = (await TowerSave.open()).loadRun()!;
    expect(run.floor, 2);
    expect(run.refused, {1});
  });

  testWidgets('a lost fight ends the run on the end screen', (tester) async {
    await _open(
      tester,
      fight: (context, run, data) async =>
          const TowerFightResult(won: false, healthLeft: 0),
      prefs: saved(_fresh),
    );
    await tester.tap(find.byKey(const Key('tower_fight')));
    await _settle(tester);
    expect(find.byKey(const Key('tower_end_floor')), findsOneWidget);
    final save = await TowerSave.open();
    expect(save.loadRun(), isNull);
    expect(save.loadProgress().runs, 1);
  });

  testWidgets('a boss floor is marked, and a fight not begun changes nothing', (
    tester,
  ) async {
    await _open(
      tester,
      fight: (context, run, data) async => null,
      prefs: saved(_fresh.copyWith(floor: 10)),
    );
    expect(find.byKey(const Key('tower_danger_band')), findsOneWidget);
    expect(find.text('FLOOR 10 · BOSS'), findsOneWidget);
    await tester.tap(find.byKey(const Key('tower_fight')));
    await _settle(tester);
    expect(find.text('Floor 10 of 30'), findsOneWidget);
    expect(find.byKey(const Key('tower_fight')), findsOneWidget);
    expect((await TowerSave.open()).loadRun()?.floor, 10);
  });

  testWidgets('the real fight runs on the Tower hero, apart from the story', (
    tester,
  ) async {
    await _open(tester, prefs: saved(_fresh));
    await tester.tap(find.byKey(const Key('tower_fight')));
    for (var i = 0;
        i < 20 && find.byType(FightScreen).evaluate().isEmpty;
        i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byType(FightScreen), findsOneWidget);
    // Under the fight, the session is the run's hero's, not the story's.
    final inFight = ProviderScope.containerOf(
      tester.element(find.byType(FightScreen)),
    );
    final hero = inFight.read(playerSessionProvider);
    expect(hero.professionId, 'warrior');
    expect(hero.currentHealth, 20);
    final story = ProviderScope.containerOf(
      tester.element(find.byType(TowerFloorScreen, skipOffstage: false)),
    );
    expect(identical(inFight, story), isFalse);
    expect(story.read(playerSessionProvider).professionId, isNot('warrior'));
    // A win comes back to the floor's cards.
    Navigator.of(tester.element(find.byType(FightScreen))).pop(true);
    await _settle(tester);
    await _pastLevelUp(tester);
    expect(find.byKey(const Key('loot_sheet')), findsOneWidget);
  });

  testWidgets(
    'the first win offers the clans\' gifts; a gift taken moves standing',
    (tester) async {
      await _open(
        tester,
        fight: (context, run, data) async =>
            TowerFightResult(won: true, healthLeft: run.health),
        prefs: saved(_fresh),
      );
      expect(find.byKey(const Key('tower_sworn')), findsOneWidget);
      expect(find.text('Unsworn'), findsOneWidget);
      await tester.tap(find.byKey(const Key('tower_fight')));
      await _settle(tester);
      await _pastLevelUp(tester);
      await _takeSpoils(tester);
      // Core's rule (docs/simulation/tower-clan-offers.md): the first floor
      // won always deals the clans, each a gift; no clan stands at the
      // oath's step yet, so no oath.
      final atTable = (await TowerSave.open()).loadRun()!;
      final offer = atTable.offer;
      expect(offer, isNotEmpty);
      expect(offer.every((r) => r.clan.isNotEmpty), isTrue);
      expect(offer.where((r) => r.kind == TowerRewardKind.clanOath), isEmpty);
      expect(find.byKey(const Key('tower_offer_frame')), findsOneWidget);
      // Each gift card says what it moves (its clan +2) and the oath's way
      // (v2.10.450, UX-2's oath line: "Oath 0/4" on a climb at the oath's own
      // pace; the standing once sworn).
      expect(find.textContaining('+$towerGiftStanding'), findsWidgets);
      expect(
        find.textContaining('Oath 0/${towerOathStepOf(atTable)}'),
        findsWidgets,
      );
      expect(find.text('Not now (+2 coins)'), findsOneWidget);
      await tester.tap(find.byKey(const Key('tower_card_0')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('tower_take')));
      await tester.pump();
      // The pick counts at Confirm.
      await tester.tap(find.byKey(const Key('tower_confirm')));
      await _settle(tester);
      final run = (await TowerSave.open()).loadRun()!;
      expect(run.taken[1]?.clan, offer.first.clan);
      expect(run.floor, 2);
      expect(towerStandingOf(run, _data!)[offer.first.clan], towerGiftStanding);
      expect(find.text('Unsworn'), findsOneWidget);
    },
  );

  testWidgets(
      'a clan at the oath\'s step deals its oath; sworn, the floor '
      'shows it', (tester) async {
    await _open(
      tester,
      fight: (context, run, data) async =>
          TowerFightResult(won: true, healthLeft: run.health),
      // Three Mire gifts taken: standing 6, the oath due.
      prefs: saved(
        _fresh.copyWith(
          floor: 4,
          taken: {
            for (var f = 1; f <= 3; f++)
              f: const TowerReward(
                TowerRewardKind.skill,
                id: 'heavy_attack',
                clan: 'mire',
              ),
          },
        ),
      ),
    );
    expect(find.text('Unsworn'), findsOneWidget);
    await tester.tap(find.byKey(const Key('tower_fight')));
    await _settle(tester);
    await _pastLevelUp(tester);
    await _takeSpoils(tester);
    final atTable = (await TowerSave.open()).loadRun()!;
    final offer = atTable.offer;
    final at = offer.indexWhere((r) => r.kind == TowerRewardKind.clanOath);
    expect(at, 0, reason: 'the oath first');
    expect(offer[at].id, 'mire');
    // The oath card shows the clan at the oath's step (v2.10.450: the oath's
    // way, "Oath 4/4" on a climb at the oath's own pace).
    final step = towerOathStepOf(atTable);
    expect(find.textContaining('Oath $step/$step'), findsWidgets);
    await tester.tap(find.byKey(Key('tower_card_$at')));
    await tester.pump();
    expect(find.text('Swear'), findsOneWidget);
    await tester.tap(find.byKey(const Key('tower_take')));
    await tester.pump();
    // The pick counts at Confirm.
    await tester.tap(find.byKey(const Key('tower_confirm')));
    await _settle(tester);
    final run = (await TowerSave.open()).loadRun()!;
    expect(run.clanIds, ['mire']);
    expect(run.floor, 5);
    expect(find.text('Unsworn'), findsNothing);
  });
}
