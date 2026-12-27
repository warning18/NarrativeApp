// Rules 28 (the user's rule of 25 December 2026): the Empty Face shows
// empty and does nothing, so nothing may land on it or resolve through it in
// a fight, short of a skill the player places there. Every source that
// changes a face of the die in play before a fight is checked on it, for
// every calling, in the Tower and the Descent, with and without unlocks, at
// every table of the bot's climbs:
//
//  - the die's upgrades as the fight works them in (smithedFaces over
//    dice.json: the Deaf Smith, the coin sink, the basic skills' ranks,
//    the Bargains), fight_setup.dart's path;
//  - a clan's Resonance (resonantFaces), taken as lit: the worst case;
//  - the Carver's Bastion (bastionFaces: Tower Face, Bastion Slam), with
//    its whole kit: the worst case, on the fight's faces and on the bot's.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/carver_bastion.dart';
import 'package:narrative_data_app/combat/clan_dice.dart';
import 'package:narrative_data_app/combat/dice_faces.dart';
import 'package:narrative_data_app/combat/face_smithing.dart';
import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_session.dart';

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();
  final skills = data.skills.cast<String, dynamic>();
  final kit = BastionSkill.values.toSet();

  bool stillEmpty(Map<String, dynamic> f) =>
      f['type'] == 'Skill' &&
      f['linkedSkillID'] == 'tower_blank' &&
      ((f['value'] as num?)?.toInt() ?? 0) == 0;

  test('no source writes to the Empty Face before a fight, every calling', () {
    final problems = <String>[];
    final seen = <String, int>{};
    for (final calling in ['warrior', 'mage', 'rogue', 'cleric', 'ranger']) {
      for (final progress in [const TowerProgress(), towerAllUnlocked]) {
        for (final descent in [false, true]) {
          for (var seed = 1; seed <= 8; seed++) {
            void check(TowerRun run) {
              if (!run.emptyFace) return;
              final hero = towerHeroOf(run, data);
              final die = hero.diceId;
              final held = hero.ownedDice[die] ?? const [];
              final assigned = hero.diceSkillAssignments;
              final raw = data.facesOf(die);
              final session = towerSessionOf(run, data);
              final smithed = smithedFaces(raw, session.upgradesOfDie(die));
              final resonant = resonantFaces(smithed, raw: raw);
              final fight = bastionFaces(
                resonant,
                limitedFaceAssignments(raw, assigned, skills),
                kit,
              );
              final bot = bastionFaces(hero.diceFaces, assigned, kit);
              for (var i = 0; i < held.length; i++) {
                if (!isTowerEmptyFace(held[i], assigned: assigned, index: i)) {
                  continue;
                }
                seen[calling] = (seen[calling] ?? 0) + 1;
                for (final (where, faces) in [
                  ('upgrades', smithed),
                  ('resonance', resonant),
                  ('fight', fight),
                  ('bot', bot),
                ]) {
                  if (i >= faces.length || !stillEmpty(faces[i])) {
                    problems.add(
                      '$calling seed $seed '
                      '${descent ? 'descent' : 'tower'} floor ${run.floor} '
                      '$die face ${i + 1} ($where): '
                      '${i < faces.length ? faces[i] : 'missing'}',
                    );
                  }
                }
              }
            }

            playTowerRun(
              seed: seed,
              data: data,
              professionId: calling,
              progress: progress,
              descent: descent,
              onTable: (run, _) => check(run),
            );
          }
        }
      }
    }
    expect(
      problems.take(10),
      isEmpty,
      reason: '${problems.length} faces written to',
    );
    // Not empty-handed: the two callings whose start die holds it.
    expect(seen['warrior'] ?? 0, greaterThan(0), reason: '$seen');
    expect(seen['mage'] ?? 0, greaterThan(0), reason: '$seen');
  });
}
