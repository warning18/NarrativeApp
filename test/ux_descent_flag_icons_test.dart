// #1948: every foe of the Green Descent has its own icon, so its flag by the
// fire draws its shape (not a "?") and its lists show it, not a borrowed foe.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_descent.dart';
import 'package:narrative_data_app/utils/pixel_icons/enemy_icons.dart';

void main() {
  test('each Descent foe has an icon of its own', () {
    final foes = {
      for (final pool in descentFoePools) ...pool,
      for (final guards in descentGuardians.values) ...guards,
    };
    expect(foes, isNotEmpty);
    for (final id in foes) {
      expect(File('assets/icons/enemies/$id.png').existsSync(), isTrue,
          reason: '$id: its flag would show a "?"');
      expect(EnemyIcons.pathFor(id), 'assets/icons/enemies/$id.png',
          reason: '$id: its lists would draw another foe');
    }
  });
}
