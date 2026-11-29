// The plates with snow painted in take a snowless twin on the floors with no
// snow in their sky (v2.10.53): `<name>_thaw.png` beside the plate, listed in
// towerSnowlessTwins. Until Art's repaints exist the list is empty and every
// floor wears today's plate; every listed twin must be a file.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/screens/tower/tower_backdrop.dart';

void main() {
  test('a snowy floor, or a plate with no twin, wears the plate as it is', () {
    for (final floor in [1, 5, 12, 20, 25, 30]) {
      expect(towerFightScene(floor), towerFightScene(floor, snowy: true));
      expect(towerFightDicePlate(floor, snowy: true),
          contains('fight_band${towerBandOf(floor)}_dice.png'));
      if (towerSnowlessTwins.isEmpty) {
        expect(towerFightScene(floor, snowy: false), towerFightScene(floor));
        expect(towerFightDicePlate(floor, snowy: false),
            towerFightDicePlate(floor));
        expect(towerBackdropAsset(towerBandOf(floor), snowy: false),
            towerBackdropAsset(towerBandOf(floor)));
      }
    }
  });

  test('a twin is the plate\'s name with _thaw, and it exists', () {
    expect(towerPlateFor('assets/visuals/tower_ink/fight_band1_scene.png'),
        'assets/visuals/tower_ink/fight_band1_scene.png');
    for (final twin in towerSnowlessTwins) {
      expect(twin, endsWith('_thaw.png'));
      expect(File(twin).existsSync(), isTrue, reason: twin);
    }
  });
}
