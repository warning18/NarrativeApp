// The December review's rules apart from the fight screen: #1836 (Hexborn's
// gamble read by its own outcome) and the fixes' flag on a saved climb.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_coins.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_rare_cards.dart';
import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_rules4.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_skill_face.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();
  final run = towerStart(
      seed: 3,
      raceId: 'human',
      professionId: 'warrior',
      clanId: 'vigil',
      unlocksOwned: 0,
      perks: const [towerPerkKeenEye],
      data: data);

  test('#1836: with Hexborn, a Wound or a Spill reads as the Hex it is', () {
    for (final outcome in [
      TowerGambleOutcome.wound,
      TowerGambleOutcome.spill
    ]) {
      final table = run.copyWith(
          offer: const [TowerReward(TowerRewardKind.gamble)],
          gambleOutcome: outcome);
      final hero = towerHeroOf(table, data);
      expect(towerGambleOutcomeShown(table, hero), outcome);
      final hexborn = table.copyWith(levelUps: {
        6: const [TowerReward(TowerRewardKind.rare, id: towerRareHexborn)]
      });
      expect(towerGambleOutcomeShown(hexborn, hero), TowerGambleOutcome.hex);
    }
  });

  test('a climb saved before the December fixes keeps its rules', () {
    final old = run.toJson()..remove('decFixes');
    expect(TowerRun.fromJson(old).decFixes, isFalse);
    final fresh = run.copyWith(decFixes: true);
    expect(TowerRun.fromJson(fresh.toJson()).decFixes, isTrue);
  });

  test('#1852: a new skill is offered an empty face, then a plain one', () {
    var overOpen = 0, asked = 0;
    for (final calling in data.professions.keys) {
      var climb = towerStart(
              seed: 3,
              raceId: 'human',
              professionId: calling,
              clanId: 'vigil',
              unlocksOwned: 0,
              data: data)
          .copyWith(skillFace: true);
      final cards = [
        for (final MapEntry(:key, :value) in data.skills.entries)
          if (value is Map &&
              value['enemyOnly'] != true &&
              key != 'heavy_attack' &&
              (value['restrictedProfessionID'] ?? '') == calling)
            key,
      ].take(6).toList();
      for (final (i, id) in cards.indexed) {
        climb = climb.copyWith(taken: {
          ...climb.taken,
          i + 1: TowerReward(TowerRewardKind.skill, id: id),
        });
        final hero = towerHeroOf(climb, data);
        final faces = [
          for (final f in towerSkillFacesOf(climb, data, hero: hero))
            if (!f.locked) f,
        ];
        if (faces.isEmpty) break;
        asked++;
        final caster = hero.knownSpells.isNotEmpty;
        final kinds = {
          for (final f in faces)
            if (!(caster && f.type == 'Mana')) f.kind,
        };
        final first = faces.singleWhere((f) => f.recommended);
        expect(first.index, towerOfferedSkillFace(hero, id, data));
        expect(
            first.kind,
            kinds.contains(TowerSkillFaceKind.open)
                ? TowerSkillFaceKind.open
                : kinds.contains(TowerSkillFaceKind.number)
                    ? TowerSkillFaceKind.number
                    : TowerSkillFaceKind.skill,
            reason: '$calling, $id: ${faces.map((f) => f.kind.name)}');
        final bot = towerBotSkillFace(hero, id, data);
        if (first.kind != TowerSkillFaceKind.skill &&
            faces.any(
                (f) => f.index == bot && f.kind == TowerSkillFaceKind.skill)) {
          overOpen++;
        }
        climb = towerPlaceSkill(climb, data, first.index, hero: hero);
      }
    }
    expect(asked, greaterThan(10));
    expect(overOpen, greaterThan(0),
        reason: 'the bot\'s own pick, once offered here, covers a skill');
  });
}
