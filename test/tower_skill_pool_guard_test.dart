// No Tower card may offer a skill a hero never earns that way (v2.10.382,
// the manager's catch): a foe's own move (enemyOnly, e.g. Plague Bite), a
// clan's secret (hiddenClan), a sub-clan's skill (subclanId), a fusion
// (fusionOf), an ascension (ascendsSkillID), a merge-only legendary
// (unlockedViaMergeOnly), nor a basic face's skill. Every calling of every
// people, through both pools: the Level Up and boon tables
// (towerOfferFor) and the clan pouches (towerDealPouch). The forbidden set
// is read from skills.json's own fields here, not through the guard.
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_pouch.dart';
import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';

import 'support/tower_data.dart';

const _callings = ['mage', 'warrior', 'rogue', 'cleric', 'ranger'];

bool _set(Object? v) =>
    v != null && v != false && v != '' && !(v is List && v.isEmpty);

void main() {
  final data = towerDataFromAssets();
  final races = (jsonDecode(
    File('assets/gamedata/races.json').readAsStringSync(),
  ) as Map<String, dynamic>)
      .keys
      .toList();
  final forbidden = <String>{
    for (final MapEntry(:key, :value) in data.skills.entries)
      if (value is Map &&
          (value['restrictedProfessionID'] == 'basic' ||
              const [
                'enemyOnly',
                'hiddenClan',
                'subclanId',
                'fusionOf',
                'ascendsSkillID',
                'unlockedViaMergeOnly',
              ].any((f) => _set(value[f]))))
        key,
  };
  final clans = <String>{
    ...towerClanPouchSpecs.keys,
    ...data.clans.sponsors.keys,
  }.toList()
    ..sort();

  test('the guard knows every kind', () {
    expect(forbidden, contains('plague_bite'));
    expect(forbidden.length, greaterThanOrEqualTo(69));
    for (final id in forbidden) {
      expect(towerSkillOfferable(data.skills[id] as Map), isFalse, reason: id);
    }
    // An ordinary skill of a calling is still offered.
    final ordinary = data.skills.entries.firstWhere(
      (e) =>
          e.value is Map &&
          !forbidden.contains(e.key) &&
          (e.value as Map)['restrictedProfessionID'] == 'warrior',
    );
    expect(towerSkillOfferable(ordinary.value as Map), isTrue);
  });

  test('a held skill no card may offer is never raised (an old save)', () {
    final start = towerStart(
      seed: 7,
      raceId: 'human',
      professionId: 'mage',
      data: data,
    );
    // A save from before v2.10.382: a foe's skill on the die.
    final hero = towerHeroOf(start, data).copy()
      ..unlockedSkillIds.add('warden_bone_storm')
      ..diceSkillAssignments['0'] = 'warden_bone_storm';
    expect(forbidden, contains('warden_bone_storm'));
    final ups = towerRankUpsFor(
      'warrior_shield_bash',
      towerHeroView(start, hero),
      data.skills,
    );
    expect(ups, isNotNull);
    expect(ups, isNot(contains('warden_bone_storm')));
    // A merge-only legendary, earned by the fuse card, is still raised.
    expect(towerSkillRaisable(data.skills['unbreakable_will'] as Map), isTrue);
  });

  for (final calling in _callings) {
    test('no forbidden skill on any $calling card, of any people', () {
      for (final race in races) {
        final start = towerStart(
          seed: 7,
          raceId: race,
          professionId: calling,
          data: data,
        );
        final hero = towerHeroOf(start, data);
        final view = towerHeroView(start, hero);
        final offered = <String>{};
        // The tables: every floor, many draws, extra skill cards and the
        // rarity raised, so the top rarities are reached early.
        for (var floor = 1; floor <= 30; floor++) {
          for (var seed = 1; seed <= 8; seed++) {
            final offer = towerOfferFor(
              seed: seed,
              floor: floor,
              hero: view,
              items: data.items,
              dice: data.dice,
              skills: data.skills,
              spells: data.spells,
              extraSkills: 3,
              rarityBonus: seed % 4,
              boon: seed.isEven,
              levelUp: seed.isOdd,
              rules: towerRulesLive,
            );
            for (final card in offer) {
              if (card.kind == TowerRewardKind.skill) offered.add(card.id);
            }
          }
        }
        final fromTables = offered.length;
        final fromPouches = <String>{};
        // The clan pouches: each clan's, on floors up the Tower.
        for (final clan in clans) {
          for (var floor = 1; floor <= 30; floor += 3) {
            for (var seed = 1; seed <= 4; seed++) {
              final run = start.copyWith(floor: floor);
              final dealt = towerDealPouch(
                run,
                data,
                hero,
                TowerPouch(kind: TowerPouchKind.clan, id: clan),
                random: Random(seed * 97 + floor),
              );
              for (final card in dealt.offer) {
                if (card.kind == TowerRewardKind.skill) {
                  fromPouches.add(card.id);
                }
              }
            }
          }
        }
        offered.addAll(fromPouches);
        expect(fromTables, greaterThan(10), reason: '$calling $race: tables');
        expect(
          fromPouches.length,
          greaterThan(5),
          reason: '$calling $race: the pouches dealt skills too',
        );
        expect(
          offered.intersection(forbidden),
          isEmpty,
          reason: '$calling $race',
        );
      }
    });
  }
}
