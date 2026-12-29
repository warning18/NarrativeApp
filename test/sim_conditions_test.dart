// The battlefield conditions in the simulator (Ambush, Dark, Cramped, High
// Ground, Shrine), as the played fight has them: until December 2026 the
// bot's climbs rolled none, so every measured win rate left them out.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/combat/battlefield_condition.dart';
import 'package:narrative_data_app/data/sim_combat.dart';
import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_floors.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();
  // Rules 27's climb, as written (on rules 28 this seed's hero carries a
  // block of its own, which the High Ground lifts on an attack-only die).
  final run =
      playTowerRun(seed: 3, data: data, professionId: 'warrior', rules: 27);

  /// How many rounds the hero stands on average, over [tries] fights it
  /// can't win, under [condition], its die all [face].
  double stood(BattlefieldCondition? condition, Map<String, dynamic> face,
      {int foes = 1, int tries = 60}) {
    var rounds = 0;
    for (var t = 0; t < tries; t++) {
      final hero = towerHeroOf(run, data)
        ..maxHealth = 1500
        ..currentHealth = 1500
        ..potions = 0;
      hero.diceFaces = [for (var i = 0; i < 6; i++) face];
      hero.knownSpells.clear();
      rounds += simulateSimFight(
        character: hero,
        enemies: [
          for (var i = 0; i < foes; i++)
            MapEntry('slum_thug', {
              ...data.enemies['slum_thug'] as Map<String, dynamic>,
              'maxHealth': 90000,
              'damage': 60,
            }),
        ],
        chapter: 3,
        skills: data.skills,
        items: data.items,
        random: Random(t),
        clash: false,
        condition: condition,
      ).rounds;
    }
    return rounds / tries;
  }

  const attack = {'faceName': 'Slash', 'type': 'Attack', 'value': 1};
  const guard = {'faceName': 'Guard', 'type': 'Defend', 'value': 60};
  const heal = {'faceName': 'Mend', 'type': 'Heal', 'value': 60};

  test('an Ambush costs a foes\' turn, the Dark nothing the bot reads', () {
    expect(stood(BattlefieldCondition.ambush, attack),
        lessThan(stood(null, attack)));
    expect(stood(BattlefieldCondition.dark, attack), stood(null, attack));
  });

  test('the High Ground helps a Guard, the Shrine a Heal, only them', () {
    expect(stood(BattlefieldCondition.highGround, guard),
        greaterThan(stood(null, guard)));
    expect(stood(BattlefieldCondition.highGround, attack), stood(null, attack));
    expect(stood(BattlefieldCondition.shrine, heal),
        greaterThan(stood(null, heal)));
    expect(stood(BattlefieldCondition.shrine, attack), stood(null, attack));
  });

  test('Cramped holds a third foe back, not a second', () {
    expect(stood(BattlefieldCondition.cramped, attack, foes: 3),
        greaterThan(stood(null, attack, foes: 3)));
    expect(stood(BattlefieldCondition.cramped, attack, foes: 2),
        stood(null, attack, foes: 2));
  });

  test('a climb rolls them from a stream of its own', () {
    final before = towerBotConditions;
    addTearDown(() => towerBotConditions = before);
    // Every fight's end, not the floor reached: a condition changes most
    // climbs' fights but few climbs' last floor.
    List<String> reached({required bool on}) {
      towerBotConditions = on;
      final fights = <String>[];
      for (var seed = 1; seed <= 12; seed++) {
        playTowerRun(
            seed: seed,
            data: data,
            professionId: 'warrior',
            progress: towerAllUnlocked,
            onFight: (run, fight) => fights.add('$seed ${fight.floor} '
                '${fight.rounds} ${fight.healthAfter}'));
      }
      return fights;
    }

    final off = reached(on: false);
    expect(reached(on: false), off, reason: 'the same climbs twice');
    expect(reached(on: true), isNot(off), reason: 'conditions are played');
    // The shares the played fight rolls: a quarter, no Ambush on floors 1-3.
    var any = 0, early = 0;
    for (var seed = 1; seed <= 2000; seed++) {
      for (final floor in [2, 12]) {
        final rolled = rollBattlefieldCondition(
            enemyCount: 1,
            random: towerRandom(seed, floor, TowerStream.condition),
            ambush: towerAmbushRollOf(towerRulesLive, floor));
        if (rolled != null) any++;
        if (floor == 2 && rolled == BattlefieldCondition.ambush) early++;
      }
    }
    expect(any / 4000, closeTo(.25, .03));
    expect(early, 0);
  });
}
