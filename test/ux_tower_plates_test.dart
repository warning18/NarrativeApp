// Art's full set of Tower plates: every key has its picture, an ordinary
// floor always gets the same plate of its band's kinds, a special floor keeps
// its own ink plate, and the bonfire reads the standard floor line.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/screens/tower/tower_backdrop.dart';
import 'package:narrative_data_app/screens/tower/tower_bonfire.dart';

void main() {
  test('every plate key has its picture', () {
    for (final keys in towerPlateKeys.values) {
      for (final key in keys) {
        expect(
          File('assets/visuals/tower_plates/plate_$key.png').existsSync(),
          isTrue,
          reason: 'plate_$key.png',
        );
      }
    }
    for (final key in towerSpecialPlateKeys.values) {
      expect(
        File('assets/visuals/tower_plates/plate_$key.png').existsSync(),
        isTrue,
      );
    }
  });

  test('an ordinary floor has one plate, always the same, of its band', () {
    for (var floor = 1; floor <= 30; floor++) {
      if (towerFloorPlate(floor) != null) {
        expect(
          towerPlateKeyOf(floor),
          isNull,
          reason: 'floor $floor keeps its own plate',
        );
        continue;
      }
      final key = towerPlateKeyOf(floor);
      expect(key, isNotNull, reason: 'floor $floor');
      expect(towerPlateKeys[towerPlateBandOf(floor)], contains(key));
      expect(towerPlateKeyOf(floor), key, reason: 'the same on every visit');
      expect(towerGroundKeyOf(floor), 1);
    }
  });

  test('the special floors keep their ink plates while the switch is off', () {
    expect(towerSpecialPlatesOn, isFalse);
    for (final floor in [5, 10, 15, 20, 25, 30]) {
      expect(towerFloorPlate(floor), isNotNull);
      expect(towerPlateAsset(floor), isNull);
    }
  });

  test(
    'the standard floor line is the fire at x122 of 180, feet 301 of 320',
    () {
      final ground = towerBandGround[1]!;
      expect((ground.dx + 0.13) * 180, closeTo(122, 1));
      expect(ground.dy * 320, closeTo(301, 1));
    },
  );
}
