// QA guard (the user's rule of 26 December 2026, 2.10.530): no rank-up is
// empty. On a climb begun now, each rank of every skill a calling can be
// dealt raises the skill's main number (its damage, heal, mana or block) by
// one at least, whatever the hero's own damage; so does each rank of a basic
// face.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/combat_engine.dart' show maxSkillTier;
import 'package:narrative_data_app/data/tower/tower_basic_skills.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';

import 'support/tower_screens_152.dart';

void main() {
  test('every rank of every skill gains something, for every calling', () {
    final skills = data152.skills;
    final empty = <String, Set<int>>{};
    var steps = 0;
    for (final calling in ['warrior', 'mage', 'rogue', 'cleric', 'ranger']) {
      // Begun as the game begins one (TowerNotifier's start).
      final run = climb152(3, calling: calling)
          .copyWith(decFixes: towerDecFixesOn, wardRanks: towerWardRanksOn);
      final hero = towerHeroOf(run, data152);
      final dealt = [
        for (final MapEntry(key: id, value: skill) in skills.entries)
          if (skill is Map<String, dynamic> &&
              towerSkillOfferable(skill) &&
              [null, '', calling].contains(skill['restrictedProfessionID']))
            id,
      ];
      expect(dealt.length, greaterThan(10), reason: calling);
      // From a first floor's hero to a well armed one.
      for (final damage in [1, 2, 3, 4, 5, 6, 8, 10, 13, 16, 20, 25, 30]) {
        hero.baseDamage = damage;
        for (final id in dealt) {
          for (var rank = 0; rank < maxSkillTier; rank++) {
            hero.skillTiers
              ..clear()
              ..[id] = rank;
            steps++;
            if (!towerRankGains(id, towerHeroView(run, hero), skills)) {
              (empty['$calling, $id, rank ${rank + 1} to ${rank + 2}'] ??= {})
                  .add(damage);
            }
          }
        }
      }
      // The basic faces: a number each.
      for (final MapEntry(key: type, value: id)
          in basicSkillsOf(skills).entries) {
        int worth(int rank) => towerBasicFaces(
            [
              {'type': type, 'value': 2},
            ],
            skills,
            {id: rank}).single['value'] as int;
        for (var rank = 0; rank < maxSkillTier; rank++) {
          expect(worth(rank + 1), greaterThan(worth(rank)),
              reason: '$type, rank $rank');
        }
      }
    }
    expect(steps, greaterThan(5000));
    expect(empty, isEmpty,
        reason: '${empty.length} ranks give nothing (at base damage):\n'
            '${empty.entries.map((e) => '${e.key}: ${e.value.join(' ')}').join('\n')}');
  });
}
