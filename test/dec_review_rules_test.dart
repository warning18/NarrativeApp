// The December review's rules apart from the fight screen: #1836 (Hexborn's
// gamble read by its own outcome) and the fixes' flag on a saved climb.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/sim_policy.dart' show simDieValue;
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
    data: data,
  );

  test('#1836: with Hexborn, a Wound or a Spill reads as the Hex it is', () {
    for (final outcome in [
      TowerGambleOutcome.wound,
      TowerGambleOutcome.spill,
    ]) {
      final table = run.copyWith(
        offer: const [TowerReward(TowerRewardKind.gamble)],
        gambleOutcome: outcome,
      );
      final hero = towerHeroOf(table, data);
      expect(towerGambleOutcomeShown(table, hero), outcome);
      final hexborn = table.copyWith(
        levelUps: {
          6: const [TowerReward(TowerRewardKind.rare, id: towerRareHexborn)],
        },
      );
      expect(towerGambleOutcomeShown(hexborn, hero), TowerGambleOutcome.hex);
    }
  });

  test('a climb saved before the December fixes keeps its rules', () {
    final old = run.toJson()..remove('decFixes');
    expect(TowerRun.fromJson(old).decFixes, isFalse);
    final fresh = run.copyWith(decFixes: true);
    expect(TowerRun.fromJson(fresh.toJson()).decFixes, isTrue);
  });

  test(
      '#1852: a new skill is offered an empty face, then a plain one, never a '
      'face the die loses by', () {
    var overOpen = 0, asked = 0;
    for (final calling in data.professions.keys) {
      var climb = towerStart(
        seed: 3,
        raceId: 'human',
        professionId: calling,
        clanId: 'vigil',
        unlocksOwned: 0,
        data: data,
      ).copyWith(skillFace: true);
      final cards = [
        for (final MapEntry(:key, :value) in data.skills.entries)
          if (value is Map &&
              value['enemyOnly'] != true &&
              key != 'heavy_attack' &&
              (value['restrictedProfessionID'] ?? '') == calling)
            key,
      ].take(6).toList();
      for (final (i, id) in cards.indexed) {
        climb = climb.copyWith(
          taken: {
            ...climb.taken,
            i + 1: TowerReward(TowerRewardKind.skill, id: id),
          },
        );
        final hero = towerHeroOf(climb, data);
        final faces = [
          for (final f in towerSkillFacesOf(climb, data, hero: hero))
            if (!f.locked) f,
        ];
        if (faces.isEmpty) break;
        asked++;
        final caster = hero.knownSpells.isNotEmpty;
        // What the die gains by it on each face (a caster's mana left out).
        double worth(Map<String, String> assigned) => simDieValue(
              hero.diceFaces,
              assigned,
              data.skills,
              damage: hero.baseDamage,
              caster: caster,
              maxHealth: hero.maxHealth,
            );
        final base = worth(hero.diceSkillAssignments);
        double gain(TowerSkillFace f) =>
            worth({...hero.diceSkillAssignments, '${f.index}': id}) - base;
        final better = {
          for (final f in faces)
            if (!(caster && f.type == 'Mana') && gain(f) > 1e-9) f.kind,
        };
        final first = faces.singleWhere((f) => f.recommended);
        expect(first.index, towerOfferedSkillFace(hero, id, data));
        if (better.isNotEmpty) {
          expect(
            first.kind,
            better.contains(TowerSkillFaceKind.open)
                ? TowerSkillFaceKind.open
                : better.contains(TowerSkillFaceKind.number)
                    ? TowerSkillFaceKind.number
                    : TowerSkillFaceKind.skill,
            reason: '$calling, $id: ${faces.map((f) => f.kind.name)}',
          );
          expect(gain(first), greaterThan(0), reason: 'never a weaker die');
        }
        // The old bot's pick (towerBestSkillFace): the simulator now
        // places as this offer does (towerBotSkillFace, 2.10.487).
        final bot = towerBestSkillFace(
          hero.diceFaces,
          hero.diceSkillAssignments,
          id,
          data.skills,
          tiers: hero.skillTiers,
          damage: hero.baseDamage,
          caster: hero.knownSpells.isNotEmpty,
          maxHealth: hero.maxHealth,
        );
        if (first.kind != TowerSkillFaceKind.skill &&
            faces.any(
              (f) => f.index == bot && f.kind == TowerSkillFaceKind.skill,
            )) {
          overOpen++;
        }
        climb = towerPlaceSkill(climb, data, first.index, hero: hero);
      }
    }
    expect(asked, greaterThan(10));
    expect(
      overOpen,
      greaterThan(0),
      reason: 'the bot\'s own pick, once offered here, covers a skill',
    );
  });
}
