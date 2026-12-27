// QA guard for #1796 (the December 2026 review): the numbers of a die are the
// same on the Tower's screens and in its fight, whatever the climb did to its
// faces (the basic skills' ranks, the smiths, the Stranger's blood price).
// Before the fix every climb that had ranked Strike rolled other numbers than
// the ones it showed (12 climbs of 12).
//
// The screens draw the hero's own faces (towerHeroOf); the fight rolls the
// data's faces with the session's work on them (fight_setup.dart:
// smithedFaces). Compared on every die held, at every table of whole climbs
// of the bot.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/face_smithing.dart';
import 'package:narrative_data_app/data/tower/tower_basic_skills.dart';
import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_session.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';

import 'support/tower_data.dart';
import 'support/tower_sweep.dart' show sweepPouchChoice;

void main() {
  final data = towerDataFromAssets();
  final basics = basicSkillsOf(data.skills.cast<String, dynamic>()).values;

  test('a die rolls the numbers its screens show, all along a climb', () {
    final wrong = <String>[];
    var ranked = 0, worked = 0;
    void look(TowerRun run) {
      final hero = towerHeroOf(run, data);
      final session = towerSessionOf(run, data, hero: hero);
      if (hero.skillTiers.keys.any((id) => id.startsWith('basic_'))) {
        ranked++;
      }
      for (final MapEntry(key: die, value: shown) in hero.ownedDice.entries) {
        final work = session.upgradesOfDie(die);
        if (work != null) worked++;
        final rolled = smithedFaces(data.facesOf(die), work);
        String numbers(List<Map<String, dynamic>> faces) =>
            [for (final f in faces) '${f['type']} ${f['value']}'].join(', ');
        if (numbers(shown) != numbers(rolled)) {
          wrong.add(
            '${run.professionId} seed ${run.seed} floor ${run.floor} '
            '$die: shown ${numbers(shown)}; rolled ${numbers(rolled)}',
          );
        }
      }
    }

    for (final calling in ['warrior', 'mage', 'rogue', 'cleric', 'ranger']) {
      for (var seed = 1; seed <= 2; seed++) {
        playTowerRun(
          seed: seed,
          data: data,
          professionId: calling,
          progress: towerAllUnlocked,
          pouchChoice: sweepPouchChoice,
          // The bot seldom ranks up a basic skill: each table is looked at
          // as it is, then with each of them ranked up once.
          onTable: (run, _) {
            look(run);
            for (final basic in basics) {
              look(
                run.copyWith(
                  taken: {
                    ...run.taken,
                    0: TowerReward(TowerRewardKind.rankUp, id: basic),
                  },
                ),
              );
            }
          },
        );
      }
    }
    expect(
      ranked,
      greaterThan(100),
      reason: 'no climb ranked a basic skill: the guard checked nothing',
    );
    expect(worked, greaterThan(100), reason: 'no die was changed by a climb');
    expect(wrong, isEmpty, reason: '${wrong.length} die or dice differ');
  });
}
