// The Green Descent's foes stand in their fights as figures (QA #1728,
// 2.10.438, Art's hand-off): every descent foe but the Gardener (who has its
// own) has a still, its file is there, and the four guardians move in the boss
// scene.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/screens/fight/fight_boss_anim.dart';
import 'package:narrative_data_app/screens/fight/fight_boss_scene.dart';
import 'package:narrative_data_app/widgets/fight_sprites.dart';

void main() {
  test('every descent foe has its figure', () {
    final enemies = (jsonDecode(
      File('assets/gamedata/enemies.json').readAsStringSync(),
    ) as Map)
        .keys
        .whereType<String>()
        .where(
          (id) => id.startsWith('descent_') && id != 'descent_gardener',
        );
    expect(enemies, hasLength(13));
    for (final id in enemies) {
      final set = enemyFightSprite(id);
      expect(set, isNotNull, reason: id);
      expect(File(set!.idleAsset).existsSync(), isTrue, reason: id);
    }
    for (final id in [
      'descent_moss_warden',
      'descent_stone_sentinel',
      'descent_bone_keeper',
      'descent_waking_finger',
      // The last boss, the Gardener, stands in his fight like the others (QA
      // group 2): a boss with no figure would hide the hero.
      'descent_gardener',
    ]) {
      expect(File(bossSouthAsset(id)!).existsSync(), isTrue, reason: id);
      for (final clip in ['idle', 'attack']) {
        expect(
          File(bossAnimAsset(id, clip)!).existsSync(),
          isTrue,
          reason: '$id $clip',
        );
      }
    }
  });
}
