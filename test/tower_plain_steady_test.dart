// v2.10.442: in the Tower a Steady face is a plain face worth 1 more
// (towerPlainSteadyFace): it no longer locks itself as it lands and ends a
// lone die's rerolls. The story's dice keep their Steady faces.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';

import 'support/tower_data.dart';

void main() {
  final raw = jsonDecode(
    File('assets/gamedata/dice.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  final story = (raw['dice'] ?? raw) as Map<String, dynamic>;
  final tower = towerDataFromAssets().dice;

  bool steady(Object? face) =>
      face is Map &&
      ((face['keywords'] as List?) ?? const []).contains('steady');

  test('no Tower die keeps a Steady face', () {
    for (final MapEntry(:key, :value) in tower.entries) {
      for (final face in ((value as Map)['faces'] as List?) ?? const []) {
        expect(steady(face), isFalse, reason: key);
      }
    }
  });

  test('each Steady face of the story is worth 1 more in the Tower', () {
    var seen = 0;
    for (final id in [
      'cinder_die',
      'vigil_die',
      'iron_die',
      'bulwark_die',
      'headsman_die',
      'chorus_die',
    ]) {
      final before = (story[id] as Map)['faces'] as List;
      final after = (tower[id] as Map)['faces'] as List;
      expect(after.length, before.length, reason: id);
      for (var i = 0; i < before.length; i++) {
        if (!steady(before[i])) {
          expect(after[i], before[i], reason: '$id face $i unchanged');
          continue;
        }
        seen++;
        expect(
          (after[i] as Map)['value'],
          ((before[i] as Map)['value'] as num) + towerSteadyFaceBonus,
          reason: '$id face $i',
        );
        expect((after[i] as Map)['type'], (before[i] as Map)['type']);
      }
    }
    expect(seen, 6, reason: 'one Steady Guard on each of the six dice');
  });

  test("the story's dice keep their Steady faces", () {
    expect(((story['cinder_die'] as Map)['faces'] as List).any(steady), isTrue);
    expect(((story['vigil_die'] as Map)['faces'] as List).any(steady), isTrue);
  });
}
