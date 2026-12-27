// The armour meter's Tower retune (v2.10.239, the unified armour): a climb
// with the meter on (TowerRun.armourMeter) reads towerArmour*; one with it
// off is exactly as before.
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/combat/armour_meter.dart';
import 'package:narrative_data_app/data/tower/tower_floors.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';

void main() {
  const callings = ['cleric', 'mage', 'ranger', 'rogue', 'warrior'];

  test('the meter off: the scales and the health per unlock as before', () {
    for (final p in callings) {
      expect(
        towerProfessionScaleOf(p, events: towerPeacefulEvents),
        towerProfessionScaleOf(p, events: towerPeacefulEvents, armour: false),
      );
      for (final rules in [towerRetuneRules, towerKnobRules, towerRulesMax]) {
        expect(
          towerRulesScaleOf(rules, p, floor: 12),
          towerRulesScaleOf(rules, p, floor: 12, armour: false),
        );
        expect(
          towerHealthPerUnlockFor('human', p, rules: rules),
          towerHealthPerUnlockFor('human', p, rules: rules, armour: false),
        );
      }
    }
  });

  test('the meter on: the peaceful foes 1.25, the per-calling retune', () {
    expect(
      towerProfessionScaleOf(
            'mage',
            events: towerPeacefulEvents,
            armour: true,
          ) /
          towerProfessionScaleOf('mage', events: towerPeacefulEvents),
      closeTo(towerArmourPeacefulFoeScale / towerPeacefulFoeScale, 1e-12),
    );
    // Only the peaceful climbs: the others keep their scale.
    expect(
      towerProfessionScaleOf('mage', armour: true),
      towerProfessionScaleOf('mage'),
    );
    const rules = towerRulesMax;
    for (final p in callings) {
      final ratio =
          towerRulesScaleOf(rules, p, floor: 12, armour: true) /
          towerRulesScaleOf(rules, p, floor: 12);
      final expected = towerArmourProfessionScale[p] == null
          ? 1.0
          : towerArmourProfessionScale[p]! /
                towerRetuneSurvivalProfessionScale[p]!;
      expect(ratio, closeTo(expected, 1e-12), reason: p);
      expect(
        towerHealthPerUnlockFor('human', p, rules: rules, armour: true) /
            towerHealthPerUnlockFor('human', p, rules: rules),
        closeTo(
          towerArmourHealthPerUnlockScale *
              towerArmourProfessionHealthPerUnlock[p]! /
              (towerSurvivalHealthPerUnlockScale *
                  (towerSurvivalProfessionHealthPerUnlock[p] ?? 1.0)),
          1e-12,
        ),
        reason: p,
      );
    }
  });

  test('a floor keeps its run\'s switch: built, calmed, scaled', () {
    const on = TowerFloor(
      floor: 5,
      kind: TowerFloorKind.fight,
      chapter: 1,
      extra: 1,
      enemyIds: ['x'],
      events: towerPeacefulEvents,
      rules: towerRulesMax,
      armour: true,
    );
    const off = TowerFloor(
      floor: 5,
      kind: TowerFloorKind.fight,
      chapter: 1,
      extra: 1,
      enemyIds: ['x'],
      events: towerPeacefulEvents,
      rules: towerRulesMax,
    );
    expect(on.calmed().armour, isTrue);
    expect(on.scaledBy(1.1).armour, isTrue);
    expect(off.armour, isFalse);
    expect(
      on.extraFor('rogue') / off.extraFor('rogue'),
      closeTo(
        towerArmourPeacefulFoeScale /
            towerPeacefulFoeScale *
            towerArmourProfessionScale['rogue']! /
            towerRetuneSurvivalProfessionScale['rogue']!,
        1e-12,
      ),
    );
  });

  test(
    'the unified rule: one fill, block, cap and shares for every calling',
    () {
      expect(armourMeterLive, isTrue);
      expect(armourMeterFillScale, 2);
      expect(armourMeterBlockScale, 1);
      expect(armourMeterCapShare, .5);
      expect(armourMeterFlatShare, .78);
      expect(armourMeterHealShare, .75);
      expect(armourMeterManaShare, 1.5);
      expect(armourMeterFlatCut(10), 7);
      expect(armourMeterFromHeal(10), 7);
      expect(armourMeterFromMana(3), 4);
    },
  );
}
