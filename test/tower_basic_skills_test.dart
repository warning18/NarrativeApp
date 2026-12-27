// The basic faces as skills (tower_basic_skills.dart): each numbered face is
// worth its number plus its basic skill's rank, on every die the hero holds,
// rank-up cards may raise them, and a climb begun before keeps its faces.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_basic_skills.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();
  tearDown(() => basicSkillsOverride = null);

  TowerRun start({bool on = true}) {
    basicSkillsOverride = on;
    return towerStart(
      seed: 7,
      raceId: 'human',
      professionId: 'warrior',
      data: data,
    );
  }

  int sumOf(List<Map<String, dynamic>> faces, String type) => [
        for (final f in faces)
          if (f['type'] == type) (f['value'] as num).toInt(),
      ].fold(0, (a, b) => a + b);

  int countOf(List<Map<String, dynamic>> faces, String type) =>
      faces.where((f) => f['type'] == type).length;

  test('every numbered face type has its basic skill, none in a pool', () {
    final byFace = basicSkillsOf(data.skills);
    expect(byFace, {
      'Attack': 'basic_strike',
      'Defend': 'basic_guard',
      'Heal': 'basic_mend',
      'Mana': 'basic_focus',
    });
    for (final id in byFace.values) {
      final skill = data.skills[id] as Map<String, dynamic>;
      expect(skill['restrictedProfessionID'], 'basic');
      expect(skill['isUnlocked'], isFalse);
    }
    // On since v2.10.279 (the user's "Turn on and build").
    expect(basicSkillsLive, isTrue);
  });

  test('a face reads its basic skill and its number with the rank', () {
    const attack = {'type': 'Attack', 'value': 3};
    expect(towerFaceSkillOf(attack, data.skills, const {}), (
      skillId: 'basic_strike',
      value: 3,
    ));
    expect(towerFaceSkillOf(attack, data.skills, const {'basic_strike': 2}), (
      skillId: 'basic_strike',
      value: 5,
    ));
    // Never past the last rank.
    expect(
      towerFaceSkillOf(attack, data.skills, const {'basic_strike': 9})!.value,
      6,
    );
    expect(
      towerFaceSkillOf(
        const {'type': 'Skill', 'value': 0},
        data.skills,
        const {},
      ),
      isNull,
    );
  });

  test('a rank raises every face of its kind, on every die held', () {
    final run = start();
    expect(run.basicSkills, isTrue);
    final before = towerHeroOf(run, data);
    final ranked = run.copyWith(
      taken: {
        ...run.taken,
        0: const TowerReward(TowerRewardKind.rankUp, id: 'basic_strike'),
      },
    );
    final hero = towerHeroOf(ranked, data);
    final attacks = countOf(before.diceFaces, 'Attack');
    expect(attacks, greaterThan(0));
    expect(
      sumOf(hero.diceFaces, 'Attack'),
      sumOf(before.diceFaces, 'Attack') + attacks,
    );
    expect(sumOf(hero.diceFaces, 'Defend'), sumOf(before.diceFaces, 'Defend'));
    for (final MapEntry(key: die, value: faces) in hero.ownedDice.entries) {
      final was = before.ownedDice[die]!;
      expect(
        sumOf(faces, 'Attack'),
        sumOf(was, 'Attack') + countOf(was, 'Attack'),
        reason: die,
      );
    }
    // The data's own faces untouched.
    expect(towerHeroOf(run, data).diceFaces, before.diceFaces);
  });

  test('a climb with the switch off keeps its numbers, ranked or not', () {
    final run = start(on: false);
    expect(run.basicSkills, isFalse);
    final ranked = run.copyWith(
      taken: {0: const TowerReward(TowerRewardKind.rankUp, id: 'basic_strike')},
    );
    expect(
      towerHeroOf(ranked, data).diceFaces,
      towerHeroOf(run, data).diceFaces,
    );
  });

  test('rank-up cards may raise the basic skills of the die', () {
    final run = start();
    final hero = towerHeroOf(run, data);
    final view = towerHeroView(run, hero);
    expect(view.basicSkills, isTrue);
    final basics = towerBasicRankUps(hero.diceFaces, data.skills, const {});
    expect(basics, isNotEmpty);
    // A skill that would find no face: its rank-ups end with the basics.
    final placed = hero.diceSkillAssignments.values.toSet();
    final homeless = data.skills.keys.firstWhere(
      (id) =>
          !placed.contains(id) &&
          !id.startsWith('basic_') &&
          towerRankUpsFor(id, view, data.skills) != null,
    );
    final ups = towerRankUpsFor(homeless, view, data.skills)!;
    expect(ups.sublist(ups.length - basics.length), basics);
    // Off: none of them.
    final off = towerRankUpsFor(
      homeless,
      towerHeroView(start(on: false), hero),
      data.skills,
    )!;
    expect(off.any((id) => id.startsWith('basic_')), isFalse);
    // At the last rank, no more.
    expect(
      towerBasicRankUps(hero.diceFaces, data.skills, {
        for (final id in basics) id: 3,
      }),
      isEmpty,
    );
  });

  test('the switch saves with the climb; an old save has none', () {
    final run = start();
    final back = TowerRun.fromJson(
      jsonDecode(jsonEncode(run.toJson())) as Map<String, dynamic>,
    );
    expect(back.basicSkills, isTrue);
    expect(start(on: false).toJson().containsKey('basicSkills'), isFalse);
  });
}
