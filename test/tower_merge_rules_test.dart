// The merges' rules (v2.10.449, the user's go on the merge study): on a
// climb begun with them, the fuse card is dealt on every Level Up table from
// any floor once both halves are held, until one is taken; the second half
// is drawn on a quarter of the skill draws; the merged skill sits on every
// face its halves held; and three merges play the Tower's own numbers
// (skills.json's towerOf rows), the story's keeping theirs. A climb saved
// before plays as it did.
import 'dart:convert';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/skill_merge_sources.dart';
import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_rare_cards.dart';
import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();

  TowerRun start({String professionId = 'rogue'}) => towerStart(
        seed: 7,
        raceId: 'human',
        professionId: professionId,
        data: data,
      );

  // A rogue knows its backstab from the start; the poison blade taken.
  TowerRun rogue({int floor = 2}) => start().copyWith(
        floor: floor,
        status: TowerStatus.choosing,
        levelUps: {
          1: [
            const TowerReward(TowerRewardKind.skill, id: 'rogue_poison_blade')
          ],
        },
      );

  test('a new climb plays them; a climb saved before does not', () {
    expect(towerMergeRulesLive, isTrue);
    final run = start();
    expect(run.fuseCards, isTrue);
    expect(run.mergeRules, isTrue);
    final back = TowerRun.fromJson(
      jsonDecode(jsonEncode(run.toJson())) as Map<String, dynamic>,
    );
    expect(back.mergeRules, isTrue);
    final old = Map<String, dynamic>.from(run.toJson())..remove('mergeRules');
    expect(TowerRun.fromJson(old).mergeRules, isFalse);
  });

  test('three Tower copies, the story\'s numbers untouched', () {
    const tower = {
      'venomous_ambush': {'damageMod': 2, 'damageMultiplier': 1.4},
      'wrath_of_dawn': {
        'damageMod': 1,
        'damageMultiplier': 1.2,
        'healAmount': 1,
      },
      'unbreakable_will': {'healAmount': 4},
    };
    const story = {
      'venomous_ambush': {'damageMod': 4, 'damageMultiplier': 1.8},
      'wrath_of_dawn': {
        'damageMod': 4,
        'damageMultiplier': 1.6,
        'healAmount': 2,
      },
      'unbreakable_will': {'healAmount': 8},
    };
    for (final id in tower.keys) {
      final copy = data.skills['tower_$id'] as Map;
      final original = data.skills[id] as Map;
      expect(copy['towerOf'], id);
      expect(copy['name'], original['name'], reason: id);
      expect(copy['name_fr'], original['name_fr'], reason: id);
      expect(copy['inflictsStatus'], original['inflictsStatus'], reason: id);
      for (final MapEntry(:key, :value) in tower[id]!.entries) {
        expect(copy[key], value, reason: '$id $key');
        expect(original[key], story[id]![key], reason: '$id $key (story)');
      }
      // Never offered on a card; raised like any merged skill.
      expect(towerSkillOfferable(copy), isFalse);
      expect(towerSkillRaisable(copy), isTrue);
      expect(towerMergeResultOf(id, data, merge: true), 'tower_$id');
      expect(towerMergeResultOf(id, data), id);
    }
    // The other three keep the story's skill.
    for (final id in [
      'blazing_shadow',
      'bastion_of_stone',
      'arcane_convergence',
    ]) {
      expect(towerMergeResultOf(id, data, merge: true), id);
    }
  });

  test('the fuse card from any floor, every table, until one is taken', () {
    final run = rogue(floor: 2);
    final hero = towerHeroOf(run, data);
    expect(
      hero.unlockedSkillIds,
      containsAll(['rogue_backstab', 'rogue_poison_blade']),
    );
    for (var n = 0; n < 7; n++) {
      final at = run.copyWith(
        levelUps: {
          ...run.levelUps,
          for (var i = 0; i < n; i++) 100 + i: const [null],
        },
      );
      expect(
        towerDealRareCards(at, const [], hero, data),
        contains(
          const TowerReward(TowerRewardKind.fuse, id: 'venomous_ambush'),
        ),
        reason: 'table $n',
      );
    }
    // Taken once: never again.
    final fused = run.copyWith(
      levelUps: {
        ...run.levelUps,
        2: [const TowerReward(TowerRewardKind.fuse, id: 'venomous_ambush')],
      },
    );
    expect(towerFuseTaken(fused), isTrue);
    expect(
      towerDealRareCards(
        fused,
        const [],
        hero,
        data,
      ).where((c) => c.kind == TowerRewardKind.fuse),
      isEmpty,
    );
    // A climb saved before: from floor 6 only, as before.
    final old = TowerRun.fromJson({...run.toJson()}..remove('mergeRules'));
    expect(
      towerDealRareCards(
        old,
        const [],
        hero,
        data,
      ).where((c) => c.kind == TowerRewardKind.fuse),
      isEmpty,
    );
  });

  test('taken, the Tower copy on every face its halves held', () {
    final hero = towerHeroOf(rogue(), data);
    final faces = [
      for (final MapEntry(:key, :value) in hero.diceSkillAssignments.entries)
        if (value == 'rogue_backstab' || value == 'rogue_poison_blade') key,
    ];
    final fused = rogue().copyWith(
      levelUps: {
        ...rogue().levelUps,
        2: [const TowerReward(TowerRewardKind.fuse, id: 'venomous_ambush')],
      },
    );
    final after = towerHeroOf(fused, data);
    expect(after.unlockedSkillIds, contains('tower_venomous_ambush'));
    expect(after.unlockedSkillIds, isNot(contains('venomous_ambush')));
    expect(after.unlockedSkillIds, isNot(contains('rogue_backstab')));
    for (final f in faces) {
      expect(
        after.diceSkillAssignments[f],
        'tower_venomous_ambush',
        reason: 'face $f',
      );
    }
    // A climb saved before: the story's skill, placed as before.
    final old = TowerRun.fromJson({...fused.toJson()}..remove('mergeRules'));
    expect(
      towerHeroOf(old, data).unlockedSkillIds,
      contains('venomous_ambush'),
    );
  });

  test('the second half on about a quarter of the draws', () {
    final hero = towerHeroView(rogue(), towerHeroOf(rogue(), data));
    final partners = towerMergePartnersOf(data);
    expect(partners['rogue_backstab'], contains('rogue_poison_blade'));
    expect(towerMergePartnersOf(data, merge: false), isEmpty);
    // The backstab held, the poison blade not: a pool holding the blade.
    final view = towerHeroView(start(), towerHeroOf(start(), data));
    final random = Random(3);
    var halves = 0;
    const draws = 4000;
    for (var i = 0; i < draws; i++) {
      if (towerSecondHalfPick(
            const ['rogue_poison_blade', 'x', 'y'],
            view,
            random,
            partners,
          ) ==
          'rogue_poison_blade') {
        halves++;
      }
    }
    expect(halves / draws, closeTo(towerSecondHalfChance, .03));
    // None without partners, or with the half already held.
    expect(
      towerSecondHalfPick(
        const ['rogue_poison_blade'],
        view,
        Random(1),
        const {},
      ),
      isNull,
    );
    expect(
      towerSecondHalfPick(
        const ['rogue_poison_blade'],
        hero,
        Random(1),
        partners,
      ),
      isNull,
    );
  });

  test('a merged skill names its two sources, its Tower copy too', () {
    expect(mergeSourcesOf('venomous_ambush', data.merges, data.skills), [
      'rogue_backstab',
      'rogue_poison_blade',
    ]);
    expect(mergeSourcesOf('tower_venomous_ambush', data.merges, data.skills), [
      'rogue_backstab',
      'rogue_poison_blade',
    ]);
    expect(isMergedSkill('blazing_shadow', data.merges, data.skills), isTrue);
    expect(isMergedSkill('rogue_backstab', data.merges, data.skills), isFalse);
    // Every recipe: two sources, a result the skills hold.
    for (final MapEntry(:key, :value) in data.merges.entries) {
      if (value is! Map) continue;
      expect(
        mergeSourcesOf(key, data.merges, data.skills),
        hasLength(2),
        reason: key,
      );
    }
  });

  test('the bot fuses on its climbs, the merged skill on its die', () {
    var fused = 0, both = 0, copies = 0;
    for (final calling in ['rogue', 'cleric']) {
      for (var seed = 1; seed <= 30; seed++) {
        final run = playTowerRun(
          seed: seed,
          data: data,
          raceId: 'human',
          professionId: calling,
          progress: towerAllUnlocked,
        );
        expect(run.mergeRules, isTrue);
        final hero = towerHeroOf(run, data);
        final merged = hero.unlockedSkillIds
            .where((id) => isMergedSkill(id, data.merges, data.skills))
            .toList();
        if (merged.isEmpty) continue;
        fused++;
        // Where a Tower copy exists, the climb learned the copy.
        for (final id in merged) {
          final original = (data.skills[id] as Map)['towerOf'] ?? id;
          expect(id, towerMergeResultOf('$original', data, merge: true));
          if (id.startsWith('tower_')) copies++;
        }
        final n =
            hero.diceSkillAssignments.values.where(merged.contains).length;
        if (n >= 2) both++;
      }
    }
    expect(fused, greaterThan(0));
    expect(copies, greaterThan(0));
    expect(both, greaterThan(0));
  });

  test('a merged skill is always on a face of the die in play (#1794)', () {
    var checks = 0;
    for (final calling in ['mage', 'warrior', 'rogue', 'cleric', 'ranger']) {
      for (var seed = 1; seed <= 60; seed++) {
        void check(TowerRun run) {
          final hero = towerHeroOf(run, data);
          for (final id in hero.unlockedSkillIds) {
            if (!isMergedSkill(id, data.merges, data.skills)) continue;
            checks++;
            expect(
              hero.diceSkillAssignments.values,
              contains(id),
              reason: '$calling seed $seed floor ${run.floor}: $id',
            );
          }
        }

        check(
          playTowerRun(
            seed: seed,
            data: data,
            raceId: 'human',
            professionId: calling,
            progress: towerAllUnlocked,
            onTable: (run, _) => check(run),
          ),
        );
      }
    }
    expect(checks, greaterThan(100));
  });
}
