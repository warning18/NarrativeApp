// The Carver's Bastion in the fight (carver_bastion.dart), off with the
// Carver: the kit by Tower floor puts its faces on the die, Bedrock raises
// the meter's cap, Overbuilt turns block past the cap into Fury, and the
// arts are paid in Fury through the hooks UX's chips call.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/armour_meter.dart'
    show armourMeterCap;
import 'package:narrative_data_app/combat/battlefield_condition.dart';
import 'package:narrative_data_app/combat/carver_bastion.dart';
import 'package:narrative_data_app/combat/carver_core.dart';
import 'package:narrative_data_app/combat/encounter.dart';
import 'package:narrative_data_app/combat/fight_goal.dart';

import 'carver_harness.dart';
import 'skill_fight_harness.dart' show pumpUntil, settle, shows, tapWhenEnabled;

void main() {
  test('Bastion Slam: Heavy Blow, else the Empty Face, else the second Slash',
      () {
    Map<String, dynamic> f(String type, [String linked = '']) =>
        {'faceName': type, 'type': type, 'value': 1, 'linkedSkillID': linked};
    final starter = [
      f('Attack'),
      f('Attack'),
      f('Attack', 'heavy_attack'),
      f('Defend'),
      f('Skill'),
      f('Skill'),
    ];
    expect(bastionSlamFace(starter, const {}), 2);
    expect(bastionSlamFace(starter, const {'2': 'x'}), 1);
    final blank = [...starter]..[2] = f('Skill', 'tower_blank');
    expect(bastionSlamFace(blank, const {}), 2);
    // A new skill filled the Empty Face: the second Slash takes Slam.
    expect(bastionSlamFace(blank, const {'2': 'x'}), 1);
    final out =
        bastionFaces(blank, const {'2': 'x'}, {BastionSkill.bastionSlam});
    expect(out[1]['linkedSkillID'], bastionSlamSkillId);
    expect(out[0]['type'], 'Attack');
    // One plain attack left: Slam never takes the last one.
    expect(bastionSlamFace(blank, const {'2': 'x', '1': 'y'}), -1);
  });
  group('the rules', () {
    test('the kit comes by floor, all of it outside the Tower', () {
      expect(bastionKitAt(1), isEmpty);
      expect(
          bastionKitAt(2), {BastionSkill.towerFace, BastionSkill.shoulderIn});
      expect(bastionKitAt(12), contains(BastionSkill.bedrock));
      expect(bastionKitAt(12), isNot(contains(BastionSkill.ram)));
      expect(bastionKitAt(0), BastionSkill.values.toSet());
    });

    test('Tower Face steadies the Guard; Slam takes the Heavy Blow\'s place',
        () {
      const die = [
        {'faceName': 'Slash', 'type': 'Attack', 'value': 1},
        {'faceName': 'Guard', 'type': 'Defend', 'value': 1},
        {
          'faceName': 'Heavy Blow',
          'type': 'Skill',
          'value': 0,
          'linkedSkillID': 'heavy_attack'
        },
      ];
      final faces = bastionFaces(die, const {}, BastionSkill.values.toSet());
      expect(faces[0], die[0]);
      // The Tower Face is worth 1 more, and doesn't keep itself (v2.10.439):
      // no Steady, which locks a face as it lands (story's rule, proven by
      // steady_keeps_itself_test).
      expect(faces[1]['keywords'], isNull);
      expect(faces[1]['value'], 2);
      expect(faces[2]['linkedSkillID'], bastionSlamSkillId);
      expect(die[2]['linkedSkillID'], 'heavy_attack', reason: 'not changed');
      expect(bastionFaces(die, const {}, const {}), die);
    });

    test('Bedrock\'s cap; Overbuilt\'s Fury', () {
      expect(bastionMeterCap(40, bedrock: false), armourMeterCap(40));
      expect(bastionMeterCap(40, bedrock: true), 30);
      expect(bastionOverbuiltFury(18, 5, 20), 1, reason: '3 past: 1 Fury');
      expect(bastionOverbuiltFury(18, 4, 20), 0);
      expect(bastionOverbuiltFury(20, 6, 20), 2);
    });

    test('live with the core, and off with it', () {
      expect(carverBastionLive, isTrue);
      expect(carverBastionFor('warrior'), isTrue);
      expect(carverBastionFor('mage'), isFalse);
      carverCoreOverride = false;
      addTearDown(() => carverCoreOverride = null);
      expect(carverBastionFor('warrior'), isFalse);
    });
  });

  testWidgets('Brace is paid in Fury, once a round', (tester) async {
    carverCoreOverride = true;
    carverBastionOverride = true;
    addTearDown(() {
      carverCoreOverride = null;
      carverBastionOverride = null;
    });
    await enterCarverFight(tester,
        modifiers: const EncounterModifiers(
            forcedCondition: BattlefieldCondition.highGround,
            forcedGoal: FightGoal.slay,
            tower: true,
            armourMeter: true,
            towerFloor: 5));
    final api = carverFuryApi!;
    expect(api.isArtUnlocked('brace'), isTrue, reason: 'floor 5');
    expect(api.isArtUnlocked('shoulderIn'), isTrue, reason: 'floor 2');
    expect(api.isArtUnlocked('ram'), isFalse, reason: 'floor 16');
    expect(api.isArtUnlocked('spin'), isFalse, reason: 'not an art');
    expect(api.canUseArt('brace'), isFalse, reason: 'no Fury yet');
    expect(api.canUseArt('ram'), isFalse, reason: 'Ram comes on floor 16');
    await tapWhenEnabled(tester, 'Roll Dice');
    await pumpUntil(tester, () => shows('Confirm'));
    await settle(tester);
    await tapWhenEnabled(tester, 'Reroll (2)');
    await pumpUntil(tester, () => shows('Reroll (1)'));
    await settle(tester);
    expect(api.fury(), 2);
    expect(api.canUseArt('brace'), isTrue);
    var ticks = 0;
    api.changes.addListener(() => ticks++);
    api.useArt('brace');
    await tester.pump();
    expect(ticks, greaterThan(0), reason: 'the bar hears the art');
    expect(api.fury(), 0, reason: 'Brace costs 2 Fury');
    expect(api.canUseArt('brace'), isFalse, reason: 'once a round');
    await tester.pump(const Duration(seconds: 3));
  });
}
