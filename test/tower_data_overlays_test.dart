// The Tower's own copies of the story's data (the deep review, item 2.2,
// docs/proposals/core-deep-review.md): the foes it keeps as they were
// (towerEnemyStats), the faces of its three dice unlocks (towerDieFaces),
// and the skill rarities it deals by step (towerSkillRarities). The Tower
// reads these in place of enemies.json, dice.json and skills.json, so a
// story change to one of them does not reach the climb. This guard lists
// them: a new overlay, a dropped one, or a story change under one fails
// here with what to decide, so the split stays a choice and never an
// accident.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_tables.dart';

Map<String, dynamic> _json(String name) =>
    jsonDecode(File('assets/gamedata/$name').readAsStringSync())
        as Map<String, dynamic>;

void main() {
  final enemies = _json('enemies.json');
  final dice = _json('dice.json');
  final skills = _json('skills.json');

  test(
      'the foes the Tower keeps as they were: the list, and the story under '
      'each', () {
    // The story's values under each overlay when it was set (v1.926, the
    // story difficulty review). A story change to one of these fields
    // fails here: decide whether the Tower follows it (drop or change the
    // overlay) or keeps its own (update the story value below).
    const story = {
      'inquisition_soldier': {'maxHealth': 26, 'brace': 55},
      'inquisition_auxiliary': {'maxHealth': 21},
      'drowned_pilgrim': {'maxHealth': 28, 'damage': 3},
      'void_hound': {'maxHealth': 24, 'guile': 2, 'pack_howl': 8},
      'dock_overseer': {'maxHealth': 36, 'damage': 5, 'guile': 3},
      'hollow_court_inquisitor': {'maxHealth': 49},
    };
    expect(
      towerEnemyStats.keys.toSet(),
      story.keys.toSet(),
      reason: 'an overlay was added or dropped: list it here with the '
          "story's values under it",
    );
    for (final MapEntry(key: id, value: fields) in story.entries) {
      final record = enemies[id] as Map<String, dynamic>?;
      expect(record, isNotNull, reason: '$id is gone from enemies.json');
      final moves = {
        for (final m in (record!['skillMoves'] as List?) ?? const [])
          if (m is Map) m['skillID']: m['chance'],
      };
      for (final MapEntry(key: field, value: value) in fields.entries) {
        final now = record.containsKey(field) ? record[field] : moves[field];
        expect(
          now,
          value,
          reason: "the story changed $id's $field ($value -> $now) under "
              "the Tower's overlay: follow it or keep the Tower's",
        );
      }
      // What the Tower fights: its own numbers, not the story's.
      final tower = towerEnemyRecord(id, record);
      final overlay = towerEnemyStats[id]!;
      for (final MapEntry(:key, :value) in overlay.entries) {
        if (key == 'moves') continue;
        expect(tower[key], value, reason: '$id $key');
      }
    }
    // A foe with no overlay is fought as the story has it.
    final plain = enemies.keys.firstWhere((id) => !story.containsKey(id));
    expect(
      towerEnemyRecord(plain, enemies[plain] as Map<String, dynamic>),
      enemies[plain],
    );
  });

  test("the dice the Tower re-faces: each face taken from the die's own", () {
    expect(
        towerDieFaces.keys.toSet(),
        {
          'flame_die',
          'tide_die',
          'tearglass_die',
        },
        reason: 'a re-faced die was added or dropped: list it here');
    for (final MapEntry(key: id, value: faces) in towerDieFaces.entries) {
      final die = dice[id] as Map<String, dynamic>?;
      expect(die, isNotNull, reason: '$id is gone from dice.json');
      final names = {
        for (final f in die!['faces'] as List) (f as Map)['faceName'],
      };
      for (final face in faces) {
        expect(
          names,
          contains(face['from']),
          reason: "$id's Tower face is built from ${face['from']}, which "
              'dice.json no longer has',
        );
      }
      // The die keeps its size.
      expect(faces, hasLength((die['faces'] as List).length), reason: id);
    }
  });

  test(
    'the skill rarities the Tower deals cover every rarity of skills.json',
    () {
      final dealt = {for (final step in towerSkillRarities) ...step};
      final used = {
        for (final s in skills.values)
          if (s is Map && s['rarity'] != null)
            s['rarity'].toString().toLowerCase(),
      };
      expect(
        used.difference(dealt),
        isEmpty,
        reason: 'skills.json has a rarity the Tower never deals',
      );
    },
  );
}
