// Armour as a fight meter (combat/armour_meter.dart, docs/proposals/
// armour-pool.md): off by default; the rules; a Tower climb keeps the
// switch as it began, and its fights play it on the bot's headless fight.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/armour_meter.dart';
import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();
  tearDown(() => armourMeterOverride = null);

  test('on in the Tower, off in the story; a test can still turn it off', () {
    expect(armourMeterLive, isTrue);
    expect(armourMeterOn, isTrue);
    // The user's choice A (v2.10.260): story fights keep the armour cut.
    expect(armourMeterStoryLive, isFalse);
    expect(armourMeterStoryOn, isFalse);
    // The Settings row "Try the armour meter" tries it in the story too.
    armourMeterOverride = true;
    expect(armourMeterStoryOn, isTrue);
    armourMeterOverride = false;
    expect(armourMeterOn, isFalse);
    expect(armourMeterStoryOn, isFalse);
  });

  test('the opening fill: armour × the scale, up to half the max health', () {
    expect(armourMeterOpening(8, 200), 8 * armourMeterFillScale);
    expect(armourMeterOpening(0, 200), 0);
    expect(armourMeterOpening(-3, 200), 0);
    // The cap.
    expect(armourMeterOpening(50, 100), armourMeterCap(100));
    expect(armourMeterCap(100), 50);
  });

  test('a turn\'s block raises it, never past the cap, never down', () {
    expect(armourMeterRaised(10, 2, 200), 10 + 2 * armourMeterBlockScale);
    expect(armourMeterRaised(10, 0, 200), 10);
    expect(armourMeterRaised(48, 5, 100), 50);
    // Already past the cap (a smaller max health later): kept, not cut.
    expect(armourMeterRaised(60, 2, 100), 60);
  });

  test('a blow drains the meter first, the rest gets through', () {
    expect(armourMeterSoak(7, 10), (damage: 0, meter: 3));
    expect(armourMeterSoak(12, 10), (damage: 2, meter: 0));
    expect(armourMeterSoak(5, 0), (damage: 5, meter: 0));
    expect(armourMeterSoak(0, 4), (damage: 0, meter: 4));
  });

  test('a climb keeps the switch as it began, saved with it', () {
    TowerRun begin() => towerStart(
          seed: 3,
          raceId: 'human',
          professionId: 'warrior',
          data: data,
        );
    armourMeterOverride = false;
    final off = begin();
    expect(off.armourMeter, isFalse);
    expect(off.toJson().containsKey('armourMeter'), isFalse);
    armourMeterOverride = true;
    final on = begin();
    expect(on.armourMeter, isTrue);
    final back = TowerRun.fromJson(
      jsonDecode(jsonEncode(on.toJson())) as Map<String, dynamic>,
    );
    expect(back.armourMeter, isTrue);
    // Switched off later, the climb plays on as it began.
    armourMeterOverride = false;
    expect(back.armourMeter, isTrue);
    // Its fight carries it to the fight screen.
    final floor = towerFloorOf(on, data);
    expect(
      floor.modifiersFor('warrior', armourMeter: on.armourMeter).armourMeter,
      isTrue,
    );
    expect(floor.modifiersFor('warrior').armourMeter, isFalse);
  });

  test('the bot climbs with the meter and the climbs play differently', () {
    var differ = 0;
    for (var seed = 1; seed <= 12; seed++) {
      armourMeterOverride = false;
      final off = playTowerRun(seed: seed, data: data);
      armourMeterOverride = true;
      final on = playTowerRun(seed: seed, data: data);
      expect(off.armourMeter, isFalse);
      expect(on.armourMeter, isTrue);
      expect(on.isOver, isTrue);
      if (on.floor != off.floor || on.health != off.health) differ++;
    }
    expect(differ, greaterThan(0));
  });

  group('the fight styles with the meter', () {
    test('the Briar Guard regains up to its opening', () {
      expect(briarMeterRegained(10, 30), 10 + briarMeterRegen);
      expect(briarMeterRegained(29, 30), 30);
      expect(briarMeterRegained(30, 30), 30);
      // Raised past the opening by its turns' blocks: kept.
      expect(briarMeterRegained(40, 30), 40);
    });

    test('the Standfast loses at most half its meter to one blow', () {
      // A blow bigger than the meter: all soaked, half lost.
      expect(standfastSoak(30, 20), (damage: 10, meter: 10));
      // A small blow drains what it soaks.
      expect(standfastSoak(4, 20), (damage: 0, meter: 16));
      // An odd meter rounds the loss up.
      expect(standfastSoak(9, 7), (damage: 2, meter: 3));
      expect(standfastSoak(5, 0), (damage: 5, meter: 0));
    });

    test('the Berserker pays Pain from the meter first', () {
      expect(painFromMeter(6, 10), (life: 0, meter: 4));
      expect(painFromMeter(6, 4), (life: 2, meter: 0));
      expect(painFromMeter(6, 0), (life: 6, meter: 0));
    });

    test('every warrior and calling climbs with the meter', () {
      armourMeterOverride = true;
      for (final calling in ['warrior', 'cleric', 'mage', 'rogue', 'ranger']) {
        for (var seed = 1; seed <= 3; seed++) {
          final run = playTowerRun(
            seed: seed,
            data: data,
            professionId: calling,
          );
          expect(run.armourMeter, isTrue);
          expect(run.isOver, isTrue, reason: '$calling $seed');
        }
      }
    });
  });
}
