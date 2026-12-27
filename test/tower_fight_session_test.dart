// The Tower's fight, apart from the story (v1.849, tower_fight_session.dart):
// under TowerFightSession.wrap, the fight reads the Tower hero
// (towerSessionOf) and whatever it does to the hero never reaches the
// story save; what it leaves goes back to the run through towerAfterFight.
import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/clan_crisis.dart' show mainClanOf;
import 'package:narrative_data_app/combat/face_smithing.dart' show smithedFaces;
import 'package:narrative_data_app/data/tower/tower_bargains.dart';
import 'package:narrative_data_app/data/tower/tower_fresh.dart'
    show TowerBargainDeal;
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_session.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/main.dart';
import 'package:narrative_data_app/providers/fight_random_provider.dart';
import 'package:narrative_data_app/providers/player_session_provider.dart';
import 'package:narrative_data_app/providers/tower_fight_session.dart';
import 'package:narrative_data_app/screens/fight_screen.dart';

import 'support/pump.dart';
import 'support/mocks.dart';
import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();
  TowerRun run() => towerStart(
        seed: 3,
        raceId: 'human',
        professionId: 'warrior',
        clanId: 'vigil',
        unlocksOwned: 5,
        data: data,
      );

  test('the session is the Tower hero: its health, dice, potions and clan', () {
    final r = run();
    final hero = towerHeroOf(r, data);
    final s = towerSessionOf(r, data);
    expect(s.maxHealth, hero.maxHealth);
    expect(s.currentHealth, r.health);
    expect(s.level, hero.level);
    expect(s.equippedDiceId, hero.diceId);
    expect(s.ownedDiceIds, containsAll(hero.ownedDice.keys));
    expect(s.potionCount, towerFlask + 5 ~/ towerUnlocksPerPotion);
    expect(s.raceId, 'human');
    expect(s.professionId, 'warrior');
    expect(mainClanOf(s.politics), 'vigil');
    expect(s.gold, 0);
    expect(s.flags, isEmpty);
  });

  test('the played fight rolls the Deaf Smith\'s faces (#1398)', () {
    const floor = 14;
    final base = run().copyWith(
      floor: floor + 1,
      store: floor,
      freshBargains: true,
      bargainDeals: {floor: TowerBargainDeal.smith.name},
    );
    final faces = towerSmithDealFacesOf(towerHeroOf(base, data))!;
    final took = towerTakeFreshBargain(
      base,
      data,
      floor,
      TowerBargainDeal.smith,
      true,
    );
    final smithed = towerHeroOf(took, data).ownedDice[faces.die]!;
    expect(smithed, isNot(data.facesOf(faces.die)));
    // Nothing changed but rules 28's Empty Face (FaceUpgrade.blank).
    expect([
      for (final ups in TowerFightSession(base, data).start.diceUpgrades.values)
        for (final u in ups.values)
          if (!u.blank) u,
    ], isEmpty);
    // The fight works the session's die upgrades into dice.json's faces
    // (fight_setup.dart's smithed, as in the story): the hero's faces.
    final session = TowerFightSession(took, data).start;
    final fought = smithedFaces(
      data.facesOf(faces.die),
      session.upgradesOfDie(faces.die),
    );
    expect(
      [for (final f in fought) f['value']],
      [for (final f in smithed) f['value']],
    );
    expect(fought, smithed);
  });

  testWidgets('a fight under it reads the Tower hero; the story save stays', (
    tester,
  ) async {
    mockTts();
    const story = {
      'raceId': 'elf',
      'professionId': 'mage',
      'ownedDiceIds': ['starter_die'],
      'equippedDiceId': 'starter_die',
      'gold': 321,
      'maxHealth': 40,
      'currentHealth': 40,
    };
    SharedPreferences.setMockInitialValues({
      'player_session': jsonEncode(story),
    });
    usePhone(tester, const Size(390, 844));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [fightRandomProvider.overrideWithValue(() => Random(7))],
        child: const MyApp(),
      ),
    );
    await settleApp(tester);
    final outer = ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    );
    final storySession = outer.read(playerSessionProvider);
    final saved = (await tester.runAsync(SharedPreferences.getInstance))!
        .getString('player_session');

    final r = run();
    final fight = TowerFightSession(r, data);
    final floor = towerFloorOf(r, data);
    final navigator = tester.state<NavigatorState>(
      find.byType(Navigator).first,
    );
    navigator.push(
      MaterialPageRoute<bool>(
        builder: (_) => fight.wrap(
          FightScreen(
            enemyId: floor.enemyIds.first,
            enemy: data.enemies[floor.enemyIds.first] as Map<String, dynamic>,
            modifiers: floor.modifiersFor(r.professionId),
          ),
        ),
      ),
    );
    await settleApp(tester);
    expect(find.byType(FightScreen), findsOneWidget);

    // Below the scope the hero is the Tower's.
    final inner = ProviderScope.containerOf(
      tester.element(find.byType(FightScreen)),
    );
    expect(inner.read(playerSessionProvider).maxHealth, fight.start.maxHealth);
    expect(inner.read(playerSessionProvider).raceId, 'human');

    // A Tower floor has no retreat: once the fight starts it is won or lost.
    // The page before the fight, while there is one (2.10.522 opens the
    // fight directly).
    final enter = find.byKey(const Key('fight_enter_battle'));
    if (enter.evaluate().isNotEmpty) {
      await tester.ensureVisible(enter);
      await tester.tap(enter);
    }
    await settleApp(tester);
    expect(find.byIcon(Icons.directions_run), findsNothing);

    // What the fight does to the hero stays in the Tower's session.
    await tester.runAsync(() async {
      final notifier = inner.read(playerSessionProvider.notifier);
      await notifier.consumePotion();
      await notifier.applyCombatResult(hpAfter: 7, goldGain: 50, xpGain: 10);
    });
    expect(fight.healthLeft, 7);
    expect(fight.current.potionCount, fight.start.potionCount - 1);

    // The story's hero and its save are as they were.
    expect(outer.read(playerSessionProvider).gold, storySession.gold);
    expect(outer.read(playerSessionProvider).raceId, 'elf');
    final prefs = (await tester.runAsync(SharedPreferences.getInstance))!;
    expect(prefs.getString('player_session'), saved);

    // The result goes back to the run.
    final after = fight.after(r, won: true);
    expect(after.status, TowerStatus.choosing);
    expect(after.health, greaterThanOrEqualTo(7));
    expect(fight.after(r, won: false).status, TowerStatus.dead);
    // The fight has begun, so the page holds: take the tree down instead.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 10));
  });
}
