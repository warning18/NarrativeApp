// The armour meter's read before Confirm (v2.10.245, QA's find): with the
// player's dice down, the hero's bar must say what the round will take. The
// preview fills the meter from the dice on the table (a share of each heal
// that lands on the member, of its own Mana face) the way Confirm does, both
// through armourMeterGained, then adds the turn's block in the foes' turn.
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/combat/armour_meter.dart';

void main() {
  test('a gain fills the meter up to the cap, never lowers it', () {
    // Max health 100: the cap is 50.
    expect(armourMeterCap(100), 50);
    expect(armourMeterGained(10, 6, 100), 16);
    expect(armourMeterGained(48, 6, 100), 50);
    expect(armourMeterGained(10, 0, 100), 10);
    expect(armourMeterGained(10, -3, 100), 10);
    // Already past the cap (a smaller max health later): kept.
    expect(armourMeterGained(60, 6, 100), 60);
  });

  test('the faces one by one (Confirm) or summed (the preview): the same', () {
    for (final start in [0, 7, 30, 49, 50, 64]) {
      for (final gains in [
        [3],
        [3, 4],
        [9, 1, 20],
        [0, 12],
        [40, 40],
      ]) {
        var oneByOne = start;
        for (final g in gains) {
          oneByOne = armourMeterGained(oneByOne, g, 100);
        }
        final summed = armourMeterGained(
          start,
          gains.fold(0, (a, b) => a + b),
          100,
        );
        expect(summed, oneByOne, reason: 'start $start, gains $gains');
      }
    }
  });

  test('QA\'s cases: a heal and a Mana face before the block', () {
    // A heal of 8 (6 into the meter) and a Mana face of 2 (3 into it), the
    // meter at 4, max health 60 (cap 30), a block of 2: the foes' blow
    // meets 4 + 6 + 3 = 13, then + 2 × the block scale.
    final afterFaces = armourMeterGained(
      4,
      armourMeterFromHeal(8) + armourMeterFromMana(2),
      60,
    );
    expect(afterFaces, 13);
    expect(
      armourMeterRaised(afterFaces, 2, 60),
      13 + 2 * armourMeterBlockScale,
    );
    // A blow of 9 is soaked whole: the bar must say 0, not -9 + the block.
    final soak = armourMeterSoak(9, armourMeterRaised(afterFaces, 2, 60));
    expect(soak.damage, 0);
    // A heal at full health still fills it (the simulator and Confirm both
    // count the whole heal; the meter-on Tower numbers were tuned so).
    expect(armourMeterGained(0, armourMeterFromHeal(12), 60), 9);
  });
}
