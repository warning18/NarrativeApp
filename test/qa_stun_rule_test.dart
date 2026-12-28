// QA guard (the user's yes of 27 December 2026, rules 34): the hero never
// loses two rounds in a row to a stun or a freeze. Against foes that stun or
// freeze at every turn, whatever the calling, in the Tower and the Descent: a
// hero who loses at most every other round always gets to win; one who can
// lose them all is locked out for good (rules 33, kept as the witness).
// The played page's half: fight_round_lost_test.dart.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_descent.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';

import 'support/tower_data.dart';

void main() {
  final real = towerDataFromAssets();

  /// The game's tables, every foe knowing only [skill], landing each turn.
  TowerData foesWith(String skill) => TowerData(
        races: real.races,
        professions: real.professions,
        gameConfig: real.gameConfig,
        dice: real.dice,
        skills: real.skills,
        items: real.items,
        spells: real.spells,
        trainingPaths: real.trainingPaths,
        clans: real.clans,
        factions: real.factions,
        merges: real.merges,
        skillTrees: real.skillTrees,
        enemies: {
          for (final e in real.enemies.entries)
            e.key: {
              ...(e.value as Map<String, dynamic>),
              'maxHealth': 500,
              'damage': 1,
              'skillMoves': [
                {
                  'skillID': skill,
                  'condition': 'Chance',
                  'requiredElement': 'None',
                  'chance': 100,
                  'healthThreshold': 0,
                  'priority': 1,
                },
              ],
            },
        },
      );

  for (final skill in ['disorienting_pulse', 'frigid_grip']) {
    test('$skill at every foe\'s turn: the hero still plays and wins', () {
      final data = foesWith(skill);
      final lost = <String>[];
      var locked = 0;
      for (final descent in [false, true]) {
        for (final calling in [
          'warrior',
          'mage',
          'rogue',
          'cleric',
          'ranger'
        ]) {
          for (final rules in [towerStunRules, towerStunRules - 1]) {
            for (var seed = 1; seed <= 6; seed++) {
              final run = (descent ? descentStart : towerStart)(
                      seed: seed,
                      raceId: 'human',
                      professionId: calling,
                      rules: rules,
                      data: data)
                  .copyWith(floor: 4, foeRealDice: false);
              final hero = towerHeroOf(run, data)
                ..maxHealth = 1000000
                ..currentHealth = 1000000;
              final won = towerBotFight(
                      run: run,
                      floor: towerFloorOf(run, data),
                      hero: hero,
                      data: data,
                      random: Random(seed))
                  .won;
              if (won) continue;
              if (rules == towerStunRules) {
                lost.add('${descent ? 'descent' : 'tower'} $calling $seed');
              } else {
                locked++;
              }
            }
          }
        }
      }
      expect(lost, isEmpty, reason: 'never two rounds lost in a row');
      expect(locked, greaterThan(20),
          reason: 'the old rules lock the hero out: the foes do stun');
    });
  }
}
