// The three giants' names in the Tower and the Green Descent
// (tower_enemy_name.dart, the user's names of 24 December 2026): the
// Tower/Descent name in English and French there, the story's elsewhere.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_enemy_name.dart';

void main() {
  final enemies = jsonDecode(
    File('assets/gamedata/enemies.json').readAsStringSync(),
  ) as Map<String, dynamic>;

  /// [enemy] as the French table reads it (every `_fr` field laid over).
  Map<String, dynamic> french(Map<String, dynamic> enemy) => {
        ...enemy,
        for (final MapEntry(:key, :value) in enemy.entries)
          if (key.endsWith('_fr') && value is String && value.isNotEmpty)
            key.substring(0, key.length - 3): value,
      };

  const names = {
    'claimant_morrow': ('The Buried Watcher', 'Le Guetteur enseveli'),
    'void_sovereign': ('The Hollow Crown', 'La Couronne creuse'),
    'descent_waking_finger': ('The Root-Crowned', 'Le Couronné de racines'),
    // Floor 10's judge (the giants of floors 10, 15 and 25, rules 26).
    'inquisition_legate': ('The Blank Judge', 'Le Juge sans visage'),
  };

  test('the three giants: their Tower and Descent names, both languages', () {
    for (final MapEntry(key: id, value: (en, fr)) in names.entries) {
      final enemy = enemies[id] as Map<String, dynamic>;
      expect(towerEnemyName(enemy, id), en);
      expect(towerEnemyName(french(enemy), id), fr);
      expect(towerEnemyData(enemy)['enemyName'], en);
      // The story keeps its own name.
      expect(enemy['enemyName'], isNot(en), reason: id);
    }
  });

  test('only the giants have one; every other foe keeps its name', () {
    final withName = [
      for (final MapEntry(:key, :value) in enemies.entries)
        if (value is Map && value['towerName'] != null) key,
    ]..sort();
    expect(withName, (names.keys.toList()..sort()));
    final rat = enemies.entries.firstWhere(
      (e) =>
          e.value is Map &&
          e.value['towerName'] == null &&
          e.value['enemyName'] != null,
    );
    final data = rat.value as Map<String, dynamic>;
    expect(towerEnemyName(data, rat.key), data['enemyName']);
    expect(identical(towerEnemyData(data), data), isTrue);
    expect(towerEnemyName(null, 'x'), 'x');
  });
}
