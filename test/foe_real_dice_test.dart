// The foes' own dice as rules (foe_real_dice.dart, the trial): every foe's
// die, the face table, and what each face type plays.
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/combat_engine.dart';
import 'package:narrative_data_app/combat/foe_real_dice.dart';

void main() {
  Map<String, dynamic> load(String path) =>
      jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;
  final dice = load('assets/gamedata/dice.json');
  final enemies = load('assets/gamedata/enemies.json');
  final skills = load('assets/gamedata/skills.json');

  test('the face table is dice.json\'s, type and weight', () {
    expect(foeDieFaces.keys.toSet(), dice.keys.toSet());
    for (final MapEntry(key: id, value: die) in dice.entries) {
      final faces = (die as Map)['faces'] as List;
      expect(foeDieFaces[id]!.length, faces.length, reason: id);
      for (var i = 0; i < faces.length; i++) {
        final f = faces[i] as Map;
        expect(foeDieFaces[id]![i].$1, f['type'], reason: '$id $i');
        expect(foeDieFaces[id]![i].$2, ((f['weight'] as num?) ?? 1).toDouble(),
            reason: '$id $i');
      }
    }
  });

  test('every foe has a die of the set; bosses a twelve-faced one', () {
    for (final MapEntry(:key, :value) in enemies.entries) {
      final die = foeDieOf(key, value as Map<String, dynamic>);
      expect(foeDieFaces, contains(die), reason: key);
      if (soloOnlyEnemyIds.contains(key) || towerBossEnemyIds.contains(key)) {
        expect(foeDieFaces[die]!.length, 12, reason: key);
      }
    }
    // Its own dieId wins.
    expect(foeDieOf('x', {'kind': 'beast', 'dieId': 'holy_die'}), 'holy_die');
    expect(foeDieOf('x', {'kind': 'beast', 'dieId': 'no_such'}), 'hound_die');
  });

  test('each face type plays its kind of move', () {
    var seen = <String>{};
    for (final MapEntry(:key, :value) in enemies.entries) {
      final enemy = value as Map<String, dynamic>;
      final random = Random(key.hashCode);
      for (var i = 0; i < 60; i++) {
        final roll = rollFoeDie(
          enemyId: key,
          enemy: enemy,
          skills: skills,
          enemyCurrentHealth: 10,
          enemyMaxHealth: 20,
          random: random,
        );
        seen.add(roll.faceType);
        expect(foeDieFaces[roll.dieId]![roll.face].$1, roll.faceType);
        final intent = roll.move.intent;
        switch (roll.faceType) {
          case 'Defend':
            expect(intent, EnemyIntent.guard, reason: '$key defend');
          case 'Heal':
            expect(intent, anyOf(EnemyIntent.heal, EnemyIntent.guard),
                reason: '$key heal');
          case 'Attack':
            expect(intent, EnemyIntent.attack, reason: '$key attack');
          default:
            expect(intent, isNot(anyOf(EnemyIntent.guard, EnemyIntent.heal)),
                reason: '$key skill');
        }
      }
    }
    expect(seen, containsAll(['Attack', 'Defend', 'Skill', 'Heal']));
  });

  test('a roll is the same for the same seed', () {
    FoeDieRoll roll(int seed) => rollFoeDie(
          enemyId: 'plague_hound',
          enemy: enemies['plague_hound'] as Map<String, dynamic>,
          skills: skills,
          enemyCurrentHealth: 20,
          enemyMaxHealth: 20,
          random: Random(seed),
        );
    for (var s = 0; s < 20; s++) {
      expect(roll(s).face, roll(s).face);
      expect(roll(s).move.skillId, roll(s).move.skillId);
    }
  });

  test('the trial is off', () {
    expect(foeRealDiceLive, isFalse);
    expect(foeRealDiceOn, isFalse);
  });
}
