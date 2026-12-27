// The callings' starters unlock by Tower floor (starters_by_floor.dart):
// the first from the start, the second on floor 5, the third on floor 10;
// every starter outside the Tower. Live since v2.10.373.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/carver_core.dart';
import 'package:narrative_data_app/combat/inker_core.dart';
import 'package:narrative_data_app/combat/starters_by_floor.dart';

void main() {
  tearDown(() {
    startersByFloorOverride = null;
    starterTowerFloor = 0;
  });

  test('live; off, every starter plays on every floor', () {
    expect(startersByFloorLive, isTrue, reason: "the user's go");
    startersByFloorOverride = false;
    starterTowerFloor = 1;
    expect(starterOpen('rogue', 'lowblow'), isTrue);
  });

  test('on: one at the start, two from floor 5, three from floor 10', () {
    startersByFloorOverride = true;
    for (final entry in starterOrder.entries) {
      final calling = entry.key;
      final ids = entry.value;
      expect(ids, hasLength(3), reason: calling);
      starterTowerFloor = 1;
      expect(
        [for (final id in ids) starterOpen(calling, id)],
        [true, false, false],
        reason: calling,
      );
      starterTowerFloor = starterSecondFloor;
      expect(
        [for (final id in ids) starterOpen(calling, id)],
        [true, true, false],
        reason: calling,
      );
      starterTowerFloor = starterThirdFloor;
      expect(
        [for (final id in ids) starterOpen(calling, id)],
        [true, true, true],
        reason: calling,
      );
    }
  });

  test('outside the Tower every starter plays', () {
    startersByFloorOverride = true;
    starterTowerFloor = 0;
    expect(starterOpen('warrior', 'price'), isTrue);
  });

  test('each calling\'s own check reads it', () {
    startersByFloorOverride = true;
    starterTowerFloor = 1;
    expect(carverStarterFor('warrior', 'feet'), isTrue);
    expect(carverStarterFor('warrior', 'price'), isFalse);
    expect(inkerStarter('quick'), isTrue);
    expect(inkerStarter('lowblow'), isFalse);
  });
}
