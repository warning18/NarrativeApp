// Rules 28's Empty Face in the simulator (QA's find of 25 December 2026):
// the simulated hero must play it as a player does. An Empty Face with
// nothing set on it casts nothing, so it is worth nothing to the bot
// (simFaceValue) and the bot rolls it again while a roll is left; once a
// skill is set on it, it is that skill's face. Before, the bot took it for
// a blow of the hero's damage and kept it, and rules 28's balance was
// measured with a bot that threw turns away.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/dice_faces.dart';
import 'package:narrative_data_app/data/sim_combat.dart';
import 'package:narrative_data_app/data/sim_policy.dart';
import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();
  final skills = data.skills.cast<String, dynamic>();

  test('an Empty Face is worth nothing until a skill is set on it', () {
    for (final calling in ['warrior', 'mage', 'rogue', 'cleric', 'ranger']) {
      final run = towerStart(
        seed: 1,
        raceId: 'human',
        professionId: calling,
        data: data,
      );
      final hero = towerHeroOf(run, data);
      final faces = hero.diceFaces;
      final i = faces.indexWhere(isTowerEmptyFace);
      expect(i, greaterThanOrEqualTo(0), reason: '$calling has no Empty Face');
      expect(
        simFaceValue(
          faces,
          i,
          const {},
          skills,
          damage: hero.baseDamage,
          maxHealth: hero.maxHealth,
        ),
        0.0,
        reason: '$calling: the Empty Face casts nothing',
      );
      expect(
        simFaceValue(
          faces,
          i,
          {'$i': 'precision_thrust'},
          skills,
          damage: hero.baseDamage,
          maxHealth: hero.maxHealth,
        ),
        greaterThan(0.0),
        reason: '$calling: a skill set on it is that skill',
      );
    }
  });

  test('the placement keeps a technique face before the Empty Face', () {
    final run = towerStart(
      seed: 1,
      raceId: 'human',
      professionId: 'warrior',
      data: data,
    );
    final hero = towerHeroOf(run, data);
    final faces = hero.diceFaces;
    final empty = faces.indexWhere(isTowerEmptyFace);
    final open = [
      for (var i = 0; i < faces.length; i++)
        if (isOpenSkillFace(faces[i])) i,
    ];
    expect(open, contains(empty));
    // One open slot to fill: an open face that is not the Empty Face
    // takes it first (the study's order).
    final placed = simSkillAssignments(
      faces: faces,
      current: const {},
      unlocked: [hero.unlockedSkillIds.first],
      skills: skills,
    );
    expect(
      placed.keys,
      isNot(contains('$empty')),
      reason: 'the Empty Face is filled last: $placed',
    );
  });

  test('the bot rolls an Empty Face again while a roll is left', () {
    debugSimEmptyFaceRolled = 0;
    debugSimEmptyFaceKeptEarly = 0;
    for (final calling in ['warrior', 'mage', 'rogue', 'cleric', 'ranger']) {
      for (var seed = 1; seed <= 6; seed++) {
        playTowerRun(
          seed: seed,
          data: data,
          professionId: calling,
          progress: towerAllUnlocked,
        );
        playTowerRun(
          seed: seed,
          data: data,
          professionId: calling,
          progress: towerAllUnlocked,
          descent: true,
        );
      }
    }
    expect(
      debugSimEmptyFaceRolled,
      greaterThan(0),
      reason: 'the climbs never rolled an Empty Face',
    );
    expect(
      debugSimEmptyFaceKeptEarly,
      0,
      reason:
          'the bot kept an Empty Face $debugSimEmptyFaceKeptEarly '
          'times with a roll left (rolled $debugSimEmptyFaceRolled)',
    );
  });
}
