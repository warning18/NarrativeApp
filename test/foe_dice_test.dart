// The foes' dice (version B, the user's go of 4 December 2026): a foe's die
// is a picture of the move it already rolled. Its faces follow the odds
// resolveEnemyMove rolls with (a d10, or a d20 when the d10 is too coarse),
// so nothing about the fight changes; and what a die shows is stripped to
// the party's read: at tier none, nothing at all.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/combat_engine.dart';
import 'package:narrative_data_app/combat/foe_die.dart';
import 'package:narrative_data_app/data/tower/tower_windup_preview.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();
  final enemies = data.enemies;
  final skills = data.skills;

  Map<String, dynamic> enemyNamed(String name) => enemies.values
      .cast<Map<String, dynamic>>()
      .firstWhere((e) => e['enemyName'] == name);

  test('the White Soldier: 2 Brace, 2 Windup, 6 strikes on a d10', () {
    final faces = enemyDieFacesOf(
      enemyNamed('White Soldier'),
      skills,
      healthPercent: 100,
    );
    expect(faces, hasLength(10));
    final kinds = <MoveCategory, int>{};
    for (final f in faces) {
      kinds[f.category] = (kinds[f.category] ?? 0) + 1;
    }
    expect(kinds, {
      MoveCategory.guard: 2,
      MoveCategory.charge: 2,
      MoveCategory.attack: 6,
    });
  });

  test('every foe: the die matches the odds resolveEnemyMove rolls with', () {
    final random = Random(11);
    var checked = 0;
    for (final enemy in enemies.values.cast<Map<String, dynamic>>()) {
      for (final health in [100.0, 20.0]) {
        final odds = enemyMoveOddsOf(enemy, healthPercent: health);
        expect(odds.values.fold<double>(0, (a, b) => a + b), closeTo(1, 1e-9));
        // The engine's own rolls land as the odds say.
        const rolls = 3000;
        final seen = <String, int>{};
        for (var i = 0; i < rolls; i++) {
          final move = resolveEnemyMove(
            enemy: enemy,
            skills: skills,
            enemyCurrentHealth: health.round(),
            enemyMaxHealth: 100,
            random: random,
          );
          // A skill missing from the table falls to the plain attack.
          final id = skills.containsKey(move.skillId) ? move.skillId : '';
          seen[id] = (seen[id] ?? 0) + 1;
        }
        for (final id in {...odds.keys, ...seen.keys}) {
          final want = skills.containsKey(id) || id.isEmpty
              ? (odds[id] ?? 0) +
                    (id.isEmpty
                        ? [
                            for (final e in odds.entries)
                              if (e.key.isNotEmpty &&
                                  !skills.containsKey(e.key))
                                e.value,
                          ].fold<double>(0, (a, b) => a + b)
                        : 0)
              : 0.0;
          expect(
            (seen[id] ?? 0) / rolls,
            closeTo(want, 0.04),
            reason: '${enemy['enemyName']} $id at $health%',
          );
        }
        // The die holds every move and stays close to the odds.
        final faces = enemyDieFacesOf(enemy, skills, healthPercent: health);
        expect(
          faces.length,
          isIn([10, 20, odds.length]),
          reason: '${enemy['enemyName']}',
        );
        for (final e in odds.entries) {
          final n = faces.where((f) => f.skillId == e.key).length;
          expect(n, greaterThan(0), reason: '${enemy['enemyName']} ${e.key}');
          if (faces.length == 10) {
            expect(
              n / 10,
              closeTo(e.value, foeDieTolerance + 1e-9),
              reason: '${enemy['enemyName']} ${e.key}',
            );
          }
        }
        checked++;
      }
    }
    expect(checked, greaterThan(50));
  });

  test('the die lands on the move rolled, the same face each time', () {
    final faces = enemyDieFacesOf(
      enemyNamed('White Soldier'),
      skills,
      healthPercent: 100,
    );
    for (final id in faces.map((f) => f.skillId).toSet()) {
      final at = foeDieLandedFaceOf(faces, id, 42)!;
      expect(faces[at].skillId, id);
      expect(foeDieLandedFaceOf(faces, id, 42), at);
    }
    expect(foeDieLandedFaceOf(faces, 'no_such_move', 42), isNull);
  });

  group('what a die shows follows the read', () {
    final faces = enemyDieFacesOf(
      enemyNamed('White Soldier'),
      skills,
      healthPercent: 100,
    );
    final at = foeDieLandedFaceOf(faces, '', 3)!;
    FoeDieView view(TelegraphTier tier, {bool live = false}) => foeDieViewOf(
      enemyKey: 'e0',
      enemyId: 'white_soldier',
      tier: tier,
      faces: faces,
      landed: at,
      targetId: 'hero',
      live: live,
      next: faces.first,
    );

    test('none: nothing at all', () {
      final v = view(TelegraphTier.none);
      expect(v.faces, isEmpty);
      expect(v.landedFace, isNull);
      expect(v.targetId, isNull);
      expect(v.next, isNull);
    });

    test('target: who, nothing of the move', () {
      final v = view(TelegraphTier.target);
      expect(v.faces, isEmpty);
      expect(v.landedFace, isNull);
      expect(v.targetId, 'hero');
      expect(v.next, isNull);
    });

    test('category: each face its kind, no name, no number', () {
      final v = view(TelegraphTier.category);
      expect(v.faces, hasLength(faces.length));
      expect(v.landedFace, at);
      expect(v.faces.every((f) => f.category != null), isTrue);
      expect(
        v.faces.every(
          (f) => f.skillId == null && f.damage == null && f.element == null,
        ),
        isTrue,
      );
      expect(v.next!.category, faces.first.category);
      expect(v.next!.damage, isNull);
    });

    test('full: the moves', () {
      final v = view(TelegraphTier.full);
      expect(v.faces[at].skillId, '');
      expect(v.faces[at].damage, faces[at].damage);
      expect(v.faces[at].intent, EnemyIntent.attack);
      expect(v.next!.skillId, faces.first.skillId);
    });

    test('a foe rolled at its own turn: face down whatever the read', () {
      final v = view(TelegraphTier.full, live: true);
      expect(v.faces, isEmpty);
      expect(v.landedFace, isNull);
      expect(v.targetId, isNull);
    });
  });

  test('on since UX\'s screen of the phase (v2.10.141)', () {
    expect(foeDiceLive, isTrue);
    expect(foeDiceOn, isTrue);
    foeDiceOverride = false;
    expect(foeDiceOn, isFalse);
    foeDiceOverride = null;
  });

  // UX's landing warning (v2.10.144): a foe whose die has a Windup face
  // warns of the blow it releases, at the floor's scale.
  test('the landing knows each foe\'s wind-up, at the floor\'s scale', () {
    var warned = 0;
    for (var seed = 1; seed <= 6; seed++) {
      final run = towerStart(
        seed: seed,
        raceId: 'elf',
        professionId: 'rogue',
        data: data,
      );
      for (var floor = 1; floor <= towerTop; floor++) {
        final at = run.copyWith(floor: floor);
        final floorOf = towerFloorOf(at, data);
        final windUps = towerFoeWindUpOf(at, data);
        expect(windUps, hasLength(floorOf.enemyIds.length));
        for (var i = 0; i < windUps.length; i++) {
          final raw = enemies[floorOf.enemyIds[i]] as Map<String, dynamic>;
          final hasWindUp = enemyDieFacesOf(
            raw,
            skills,
            healthPercent: 100,
          ).any((f) => f.category == MoveCategory.charge);
          expect(
            windUps[i] != null,
            hasWindUp,
            reason: 'seed $seed floor $floor ${floorOf.enemyIds[i]}',
          );
          if (windUps[i] case final blow?) {
            expect(blow, greaterThan(0));
            warned++;
          }
        }
      }
    }
    expect(warned, greaterThan(0));
  });
}
