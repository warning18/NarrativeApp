// A new skill on a face the player chooses (tower_skill_face.dart; the
// user's answers of 5 December 2026): any Skill or numbered face but the
// die's signature, the replaced skill lost; off by default.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/dice_faces.dart'
    show isBasicFace, isOpenSkillFace, isSignatureFace;
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_one_choice.dart';
import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_skill_face.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/l10n/app_strings.dart';

import 'support/tower_data.dart';
import 'support/tower_old_rules.dart';

void main() {
  // Written with the rules of v2.10.200 off (test/support/tower_old_rules.dart).
  towerPinRulesOff();
  final data = towerDataFromAssets();
  // The suite runs with it off (flutter_test_config.dart); back to that.
  tearDown(() => towerSkillFaceOverride = false);

  // Two skills a warrior can learn, not mana skills.
  final skills = [
    for (final MapEntry(:key, :value) in data.skills.entries)
      if (value is Map &&
          key != 'heavy_attack' &&
          (value['manaCost'] as num? ?? 0) == 0)
        key,
  ]..sort();
  final a = skills[0], b = skills[1];

  /// A climb on floor 3 with skill cards [ids] taken on floors 1 and 2.
  TowerRun withCards(List<String> ids, {bool on = true}) {
    final start = towerStart(
      seed: 5,
      raceId: 'human',
      professionId: 'warrior',
      data: data,
    ).copyWith(skillFace: on);
    return start.copyWith(
      floor: 3,
      taken: {
        for (var i = 0; i < ids.length; i++)
          i + 1: TowerReward(TowerRewardKind.skill, id: ids[i]),
      },
    );
  }

  test('on by default (v2.10.200); saved with the climb', () {
    expect(towerSkillFaceLive, isTrue);
    towerSkillFaceOverride = null;
    expect(towerSkillFaceOn, isTrue);
    expect(
      towerStart(
        seed: 5,
        raceId: 'human',
        professionId: 'warrior',
        data: data,
      ).skillFace,
      isTrue,
    );
    towerSkillFaceOverride = false;
    expect(withCards([a], on: false).skillFace, isFalse);
    expect(towerPendingSkillOf(withCards([a], on: false), data), isNull);
    final run = towerPlaceSkill(withCards([a]), data, towerSkillKeptOff);
    final back = TowerRun.fromJson(
      jsonDecode(jsonEncode(run.toJson())) as Map<String, dynamic>,
    );
    expect(back.skillFace, isTrue);
    expect(back.skillPlaced, run.skillPlaced);
  });

  test('the faces offered: Skill and numbered faces, never the signature', () {
    final run = withCards([a]);
    expect(towerPendingSkillOf(run, data), a);
    expect(towerLandingStepOf(run, data), TowerLandingStep.placeSkill);
    final faces = towerSkillFacesOf(run, data);
    expect(faces, isNotEmpty);
    final hero = towerHeroOf(run, data);
    for (final f in faces.where((f) => !f.locked)) {
      expect(isSignatureFace(hero.diceFaces[f.index]), isFalse);
    }
    expect(faces.map((f) => f.kind), contains(TowerSkillFaceKind.number));
    expect(faces.where((f) => f.recommended).length, lessThanOrEqualTo(1));
  });

  test('placed on a numbered face: the die casts it there', () {
    final run = withCards([a]);
    final number = towerSkillFacesOf(
      run,
      data,
    ).firstWhere((f) => f.kind == TowerSkillFaceKind.number);
    final placed = towerPlaceSkill(run, data, number.index);
    expect(towerPendingSkillOf(placed, data), isNull);
    final hero = towerHeroOf(placed, data);
    expect(hero.diceSkillAssignments['${number.index}'], a);
    // A face not offered: nothing changes.
    expect(identical(towerPlaceSkill(placed, data, 99), placed), isTrue);
  });

  test('a replaced skill is lost, with its tiers', () {
    final first = withCards([a]);
    final face = towerSkillFacesOf(
      first,
      data,
    ).firstWhere((f) => f.kind == TowerSkillFaceKind.number).index;
    final placed = towerPlaceSkill(first, data, face);
    final second = placed.copyWith(
      taken: {
        ...placed.taken,
        2: TowerReward(TowerRewardKind.skill, id: b),
      },
    );
    expect(towerPendingSkillOf(second, data), b);
    final onA = towerSkillFacesOf(
      second,
      data,
    ).firstWhere((f) => f.index == face);
    expect(onA.kind, TowerSkillFaceKind.skill);
    expect(onA.skillId, a);
    final replaced = towerPlaceSkill(second, data, face);
    final hero = towerHeroOf(replaced, data);
    expect(hero.diceSkillAssignments['$face'], b);
    expect(hero.unlockedSkillIds, isNot(contains(a)));
    expect(hero.diceSkillAssignments.values, isNot(contains(a)));
    expect(towerLostSkillsOf(replaced), {a});
  });

  test('"Keep my die as it is": the new skill is lost', () {
    final run = withCards([a]);
    final before = towerHeroOf(run, data).diceSkillAssignments;
    final kept = towerPlaceSkill(run, data, towerSkillKeptOff);
    final hero = towerHeroOf(kept, data);
    expect(hero.unlockedSkillIds, isNot(contains(a)));
    expect(hero.diceSkillAssignments.values, isNot(contains(a)));
    expect(towerPendingSkillOf(kept, data), isNull);
    expect(towerLostSkillsOf(kept), {a});
    // The die as it was.
    expect(hero.diceSkillAssignments, {
      for (final e in before.entries)
        if (e.value != a) e.key: e.value,
    });
  });

  test('the signature face is shown locked, never offered', () {
    // The Berserker's die in play: its own skill on a signature face.
    final start = withCards([a]);
    final run = start.copyWith(
      dieChoice: 'berserker_die',
      taken: {
        ...start.taken,
        0: const TowerReward(TowerRewardKind.die, id: 'berserker_die'),
      },
    );
    final hero = towerHeroOf(run, data);
    expect(hero.diceId, 'berserker_die');
    final faces = towerSkillFacesOf(run, data);
    expect(faces.where((f) => f.locked), isNotEmpty);
    for (final f in faces) {
      expect(f.locked, isSignatureFace(hero.diceFaces[f.index]));
      if (f.locked) {
        expect(f.recommended, isFalse);
        expect(identical(towerPlaceSkill(run, data, f.index), run), isTrue);
      }
    }
  });

  test('the bot places each waiting skill', () {
    final run = towerBotPlaceSkills(withCards([a, b]), data);
    expect(towerPendingSkillOf(run, data), isNull);
    expect(run.skillPlaced, hasLength(2));
  });

  test('a skill card stays a skill while a face can take it', () {
    final run = withCards([a]);
    final view = towerHeroView(run, towerHeroOf(run, data));
    expect(view.skillFace, isTrue);
    expect(towerRankUpsFor(b, view, data.skills), isNull);
  });

  test('the words', () {
    for (final key in [
      'tower_skill_face_setting_title',
      'tower_skill_face_setting_desc',
    ]) {
      expect(hasStringKey(key), isTrue, reason: key);
    }
  });

  test("a caster's Mana face is never the pick", () {
    final faces = [
      for (final f in (data.dice['sage_die'] as Map)['faces'] as List)
        Map<String, dynamic>.from(f as Map),
    ];
    final mana = [
      for (var i = 0; i < faces.length; i++)
        if (faces[i]['type'] == 'Mana') i,
    ];
    expect(mana, isNotEmpty);
    for (final skill in data.skills.keys) {
      final pick = towerBestSkillFace(
        faces,
        const {},
        skill,
        data.skills,
        damage: 6,
        caster: true,
        maxHealth: 40,
      );
      expect(mana, isNot(contains(pick)), reason: skill);
    }
  });

  test(
    'a free open face takes the new skill: never lost while one is free',
    () {
      for (final die in ['starter_die', 'apprentice_die', 'sage_die']) {
        final faces = [
          for (final f in (data.dice[die] as Map)['faces'] as List)
            Map<String, dynamic>.from(f as Map),
        ];
        for (final skill in data.skills.keys) {
          // Only where a free open Skill face may take it.
          if (!towerSkillFaceIndexes(
            faces,
            const {},
            skill,
            data.skills,
          ).any((i) => isOpenSkillFace(faces[i]))) {
            continue;
          }
          for (final caster in [false, true]) {
            final pick = towerBestSkillFace(
              faces,
              const {},
              skill,
              data.skills,
              damage: 6,
              caster: caster,
              maxHealth: 40,
            );
            expect(
              pick,
              isNot(towerSkillKeptOff),
              reason: '$die $skill caster $caster',
            );
          }
        }
      }
    },
  );

  test('a plain face free is preselected before a skill is overwritten', () {
    // QA's play of 2.10.411: the preselected face overwrote Holy Light with a
    // plain 1-point Guard free, as simFaceValue rated a skill on a plain face
    // as the face alone (fixed in v2.10.440).
    final faces = [
      for (final f in (data.dice['apprentice_die'] as Map)['faces'] as List)
        Map<String, dynamic>.from(f as Map),
    ];
    const held = {
      '1': 'cleric_prayer',
      '4': 'elf_arcane_focus',
      '5': 'cleric_holy_light',
    };
    final pick = towerBestSkillFace(
      faces,
      held,
      'radiant_judgment',
      data.skills,
      damage: 6,
      caster: true,
      maxHealth: 40,
    );
    expect(pick, isNot(towerSkillKeptOff));
    expect(
      held.containsKey('$pick'),
      isFalse,
      reason: 'face $pick holds ${held['$pick']}',
    );
    expect(isBasicFace(faces[pick]), isTrue, reason: 'face $pick');
  });

  test('towerDieAssignmentsOf: any owned die, the one in play as played', () {
    final run = towerStart(
      seed: 4,
      raceId: 'human',
      professionId: 'mage',
      startUnlocks: const ['flame_die'],
      data: data,
    );
    final hero = towerHeroOf(run, data);
    expect(hero.ownedDice.length, greaterThan(1));
    expect(
      towerDieAssignmentsOf(run, data, hero.diceId),
      hero.diceSkillAssignments,
    );
    final other = hero.ownedDice.keys.firstWhere((d) => d != hero.diceId);
    final faces = hero.ownedDice[other]!;
    final placed = towerDieAssignmentsOf(run, data, other);
    for (final key in placed.keys) {
      expect(int.parse(key), inInclusiveRange(0, faces.length - 1));
    }
    expect(towerDieAssignmentsOf(run, data, 'no_such_die'), isEmpty);
  });
}
