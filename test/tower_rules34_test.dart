// Rules 34, the stun rule (#1842, tower_stun_rule.dart): the hero never loses
// two rounds in a row to a stun or a freeze, and from floor or depth 6 on
// every foe has a little more health, by calling. A climb begun before keeps
// its rules.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/status_effect.dart';
import 'package:narrative_data_app/data/tower/tower_descent.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_stun_rule.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/screens/tower/tower_fight_launcher.dart';

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();

  TowerRun climb(String calling, {int rules = towerRulesLive}) => towerStart(
      seed: 3,
      raceId: 'human',
      professionId: calling,
      data: data,
      rules: rules);
  TowerRun descent(String calling, {int rules = towerRulesLive}) =>
      descentStart(
          seed: 3,
          raceId: 'human',
          professionId: calling,
          data: data,
          rules: rules);

  test('rules 34 is live and the newest; a new climb and descent carry it', () {
    expect(towerRulesMax, greaterThanOrEqualTo(towerStunRules));
    expect(towerRulesLive, greaterThanOrEqualTo(towerStunRules));
    for (final start in [climb, descent]) {
      final now = start('mage'), before = start('mage', rules: 33);
      expect(now.stunRule, isTrue);
      expect(before.stunRule, isFalse);
      // Saved, read back, and kept as the climb goes on.
      expect(TowerRun.fromJson(now.toJson()).stunRule, isTrue);
      expect(TowerRun.fromJson(before.toJson()).stunRule, isFalse);
      expect(now.copyWith(floor: 9).stunRule, isTrue);
    }
    // The Descent itself stays on its own rules.
    expect(descent('mage').rules, towerDescentRules);
  });

  test('the foes\' health: by calling, from floor or depth 6, not before', () {
    const tower = {
      'warrior': 1.02,
      'mage': 1.03,
      'rogue': 1.01,
      'cleric': 1.03,
      'ranger': 1.01,
    };
    for (final MapEntry(key: calling, value: times) in tower.entries) {
      // A climb on rules 37: from rules 38 the oaths' counterweight comes on
      // top (tower_rules38_test.dart); the Descent keeps these.
      TowerRun climb37(String calling, {int rules = towerOathTermsRules - 1}) =>
          climb(calling, rules: rules);
      for (final (start, want) in [
        (climb37, times),
        (descent, calling == 'cleric' ? 1.01 : times),
      ]) {
        for (final floor in [1, 5, 6, 20]) {
          expect(towerStunFoeHealthOf(start(calling).copyWith(floor: floor)),
              floor < 6 ? 1.0 : want,
              reason: '$calling floor $floor');
          expect(
              towerStunFoeHealthOf(
                  start(calling, rules: 33).copyWith(floor: floor)),
              1.0);
        }
      }
    }
  });

  test('the app\'s fight gets the rule and the health', () {
    for (final (rules, rule, times) in [(34, true, 1.03), (33, false, 1.0)]) {
      final run = climb('mage', rules: rules).copyWith(floor: 8);
      final floor = towerFloorOf(run, data);
      final fight = towerFightScreen(run, floor, {
        for (final id in floor.enemyIds)
          id: data.enemies[id] as Map<String, dynamic>,
      });
      expect(fight.modifiers.towerStunRule, rule);
      expect(fight.modifiers.foeHealthTimes, times);
      expect(fight.modifiers.copyWith(chapter: 2).towerStunRule, rule);
      expect(fight.modifiers.copyWith(chapter: 2).foeHealthTimes, times);
    }
  });

  test('what falls off: a stun and a freeze, nothing else', () {
    const kept = [
      StatusEffect(type: StatusEffectType.chill, remainingTurns: 2),
      StatusEffect(
          type: StatusEffectType.poison, remainingTurns: 2, magnitude: 1),
    ];
    final left = withoutLostTurn(const [
      ...kept,
      StatusEffect(type: StatusEffectType.stun, remainingTurns: 1),
      StatusEffect(type: StatusEffectType.frozen, remainingTurns: 1),
    ]);
    expect(left, kept);
    expect(isStunned(left), isFalse);
  });
}
