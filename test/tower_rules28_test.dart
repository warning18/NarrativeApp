// Rules 28, the one Empty Face (the user's go of 24 December 2026): the
// start die's one Empty Face (the starter die's second Slash, the apprentice
// die's Arcane Jab), a new skill offered there first, the people's technique
// kept; each calling's foes past floor 5 (towerEmptyFaceLateScale). A climb
// begun on rules 27 keeps its die; a descent begun now has it.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/carver_bastion.dart';
import 'package:narrative_data_app/combat/dice_faces.dart';
import 'package:narrative_data_app/data/tower/tower_descent.dart';
import 'package:narrative_data_app/data/tower/tower_floors.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_rare_cards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_skill_face.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();
  TowerRun start(String calling, {int rules = towerRulesLive}) => towerStart(
        seed: 7,
        raceId: 'human',
        professionId: calling,
        rules: rules,
        data: data,
      );

  test('rules 28 onwards, 29 live; a new climb has the Empty Face', () {
    expect(towerRulesLive, 33);
    expect(towerRulesMax, 33);
    expect(start('mage').emptyFace, isTrue);
    expect(start('mage', rules: 27).emptyFace, isFalse);
    final saved = TowerRun.fromJson(start('mage').toJson());
    expect(saved.emptyFace, isTrue, reason: 'saved with the climb');
    final old = TowerRun.fromJson({...start('mage', rules: 27).toJson()});
    expect(
      old.emptyFace,
      isFalse,
      reason: 'a climb begun before keeps its die',
    );
  });

  test(
      'the Empty Face takes the starter die second Slash, the apprentice die '
      'Arcane Jab; the people technique stays', () {
    for (final (calling, index) in [
      ('warrior', 1),
      ('rogue', 1),
      ('ranger', 1),
      ('mage', 2),
      ('cleric', 2),
    ]) {
      final hero = towerHeroOf(start(calling), data);
      expect(hero.diceFaces[index]['faceName'], 'Empty Face', reason: calling);
      expect(
        isTowerEmptyFace(
          hero.diceFaces[index],
          assigned: hero.diceSkillAssignments,
          index: index,
        ),
        isTrue,
        reason: calling,
      );
      expect(
        hero.diceFaces.where((f) => f['faceName'] == 'Empty Face'),
        hasLength(1),
        reason: '$calling: one empty face',
      );
      expect(
        hero.diceFaces.last['faceName'],
        'Heritage Technique',
        reason: '$calling: the people technique kept',
      );
      final old = towerHeroOf(start(calling, rules: 27), data);
      expect(
        old.diceFaces.any((f) => f['faceName'] == 'Empty Face'),
        isFalse,
        reason: '$calling on rules 27',
      );
    }
  });

  test('a new skill is offered the Empty Face first', () {
    final hero = towerHeroOf(start('mage'), data);
    expect(towerOfferedSkillFace(hero, 'radiant_judgment', data), 2);
  });

  test("each calling's foes past floor 5, the ranger's as today", () {
    const floor = TowerFloor(
      floor: 6,
      kind: TowerFloorKind.fight,
      chapter: 1,
      extra: 1,
      enemyIds: [],
    );
    for (final (calling, scale) in [
      ('warrior', 1.045),
      ('rogue', 1.015),
      ('cleric', 1.05),
      ('mage', 1.10),
      ('ranger', 1.0),
    ]) {
      final run = start(calling).copyWith(floor: 6);
      expect(
        towerEmptyFaceFloorOf(run, floor).foeScale,
        closeTo(scale, 1e-9),
        reason: calling,
      );
      expect(
        towerEmptyFaceFloorOf(run.copyWith(floor: 5), floor).foeScale,
        1.0,
        reason: '$calling, floor 5',
      );
      expect(
        towerEmptyFaceFloorOf(
          start(calling, rules: 27).copyWith(floor: 6),
          floor,
        ).foeScale,
        1.0,
        reason: '$calling on rules 27',
      );
    }
  });

  test("the climb's own floor (towerFloorOf) carries the scale", () {
    for (final (calling, scale) in [('mage', 1.10), ('ranger', 1.0)]) {
      final run = start(calling).copyWith(floor: 6);
      final before = TowerRun.fromJson({...run.toJson()}..remove('emptyFace'));
      expect(
        towerFloorOf(run, data).foeScale / towerFloorOf(before, data).foeScale,
        closeTo(scale, 1e-9),
        reason: calling,
      );
    }
  });

  test('a descent begun now has the Empty Face, its rules kept', () {
    final run = descentStart(
      rules: 29,
      seed: 7,
      raceId: 'human',
      professionId: 'mage',
      data: data,
    );
    expect(run.emptyFace, isTrue);
    expect(run.rules, lessThan(towerEmptyFaceRules));
    expect(towerHeroOf(run, data).diceFaces[2]['faceName'], 'Empty Face');
    // A descent begun on rules 28 or 29 (rules 30 retuned two callings'
    // depths: tower_rules30_test.dart).
    // Its depths past 5: the casters' scale, and the warrior's a little
    // weaker foes (the user's choice of 25 December 2026); the rogue and
    // the ranger play today's.
    const node = TowerFloor(
      floor: 6,
      kind: TowerFloorKind.fight,
      chapter: 1,
      extra: 1,
      enemyIds: [],
    );
    for (final (calling, scale) in [
      ('mage', 1.10),
      ('cleric', 1.05),
      ('warrior', 0.97),
      ('rogue', 1.0),
      ('ranger', 1.0),
    ]) {
      final d = descentStart(
        rules: 29,
        seed: 7,
        raceId: 'human',
        professionId: calling,
        data: data,
      ).copyWith(floor: 6);
      expect(
        towerEmptyFaceFloorOf(d, node).foeScale,
        closeTo(scale, 1e-9),
        reason: '$calling in the Descent',
      );
      // Depth 5 and above it: today's foes.
      expect(
        towerEmptyFaceFloorOf(d.copyWith(floor: 5), node).foeScale,
        1.0,
        reason: '$calling at depth 5',
      );
    }
    expect(towerEmptyFaceDescentScale['warrior'], lessThan(1.0));
    // The app's own descent fight (towerFloorOf) carries the warrior's.
    final warrior = descentStart(
      rules: 29,
      seed: 7,
      raceId: 'human',
      professionId: 'warrior',
      data: data,
    ).copyWith(floor: 6);
    final old = TowerRun.fromJson({...warrior.toJson()}..remove('emptyFace'));
    expect(
      towerFloorOf(warrior, data).foeScale / towerFloorOf(old, data).foeScale,
      closeTo(0.97, 1e-9),
    );
  });

  test(
      'Bastion Slam: Heavy Blow, else on a rules-28 die its last plain '
      'Attack, never the Empty Face', () {
    Map<String, dynamic> f(String type, [String linked = '']) => {
          'faceName': type,
          'type': type,
          'value': 1,
          'linkedSkillID': linked,
        };
    final starter = [
      f('Attack'),
      f('Skill', 'tower_blank'),
      f('Skill', 'heavy_attack'),
      f('Defend'),
      f('Skill'),
      f('Skill'),
    ];
    expect(bastionSlamFace(starter, const {}), 2);
    // Heavy Blow covered: the one Slash, not the Empty Face (the user's
    // rule of 25 December 2026).
    expect(bastionSlamFace(starter, const {'2': 'x'}), 0);
    expect(
      bastionSlamFace(starter, const {'2': 'x', '0': 'y'}),
      -1,
      reason: 'never the Empty Face',
    );
    // Even with an Attack-typed blank, never it.
    final attackBlank = [...starter]..[1] = f('Attack', 'tower_blank');
    expect(bastionSlamFace(attackBlank, const {'2': 'x'}), 0);
    final today = [...starter]..[1] = f('Attack');
    expect(
      bastionSlamFace(today, const {'2': 'x'}),
      -1,
      reason: 'a die from before rules 28 keeps its rule',
    );
  });
}
