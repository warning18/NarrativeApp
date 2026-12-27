// The damage preview's payoff (#1745): heroPayoffDamage, the arithmetic the
// fight's Confirm plays (fight_dice_rules _applyHeroCore). The numbers UX-2
// measured by playing Confirm on v2.10.413 (a die of 6, a raw face of 8):
// the Carver's heavy blow 8 -> 20, the Tracker's Called Shot 8 -> 12, the
// Inker's Edge strike 8 -> 13.
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/combat/combat_engine.dart';
import 'package:narrative_data_app/combat/profession_cores.dart';

void main() {
  test('the Carver: a full Fury, the heavy blow', () {
    expect(heroPayoffDamage(8, heavyMultiplier: furyHeavyMultiplier), 20);
    // Shoulder In first, then the blow.
    expect(heroPayoffDamage(8, shoulder: 2, heavyMultiplier: 2.5), 25);
    expect(heroPayoffDamage(8), 8);
    // The Ram comes after the heavy blow; nothing to add to a miss.
    expect(heroPayoffDamage(8, heavyMultiplier: 2.5, ram: 7), 27);
    expect(heroPayoffDamage(0, ram: 7), 0);
  });

  test('the Tracker: a full Aim, the Called Shot', () {
    expect(heroPayoffDamage(8, calledShot: true), 12);
  });

  test('the Inker: the Flurry, both hits sure criticals at a full Edge', () {
    expect(heroPayoffDamage(8, flurry: true, edge: true), 13);
    expect(
      heroPayoffDamage(8, flurry: true, edge: true),
      flurryDamage(criticalDamage(8), criticalDamage(8)),
    );
    // Twist the Knife after the two hits.
    expect(heroPayoffDamage(8, flurry: true, edge: true, twist: 2), 15);
    // No Edge: the sure minimum (a critical stays a chance).
    expect(heroPayoffDamage(8, flurry: true), flurryDamage(8, 8));
  });

  test('nothing to pay off: the face as it is', () {
    expect(heroPayoffDamage(0, calledShot: true), 0);
  });
}
