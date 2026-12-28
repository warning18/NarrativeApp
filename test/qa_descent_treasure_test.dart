// QA guards (the user's yes of 27 December 2026, rules 35), over many heroes
// and tables rather than one: the deep Treasure's step up is never below +2,
// always beats what the hero wears in that slot, and never takes the place of
// a piece as good; the Descent's two plain pieces never come out anywhere else
// (a Tower climb, a shallower depth, an older descent, a story chest, a shop, a
// forge, any other table of the game).
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/descent_map.dart';
import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_descent.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_levelup_loot.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';

import 'support/tower_data.dart';

const _plain = {'descent_plain_helm', 'descent_plain_boots'};
const _callings = ['warrior', 'mage', 'rogue', 'cleric', 'ranger'];
const _slots = ['Head', 'Foot', 'Bottom', 'Top', 'Weapon'];

void main() {
  final data = towerDataFromAssets();

  int plus(String? id) {
    final m = data.items[id] as Map<String, dynamic>? ?? const {};
    return max((m['armor'] as num?)?.toInt() ?? 0,
        (m['attackDamage'] as num?)?.toInt() ?? 0);
  }

  /// Every table of real descents (or climbs), as the bot meets them.
  void tables(void Function(TowerRun run, String where) onTable,
      {required bool descent, int rules = towerRulesLive, int seeds = 12}) {
    for (final calling in _callings) {
      for (var seed = 1; seed <= seeds; seed++) {
        playTowerRun(
            seed: seed,
            data: data,
            professionId: calling,
            rules: rules,
            descent: descent,
            progress: towerAllUnlocked,
            onTable: (r, _) =>
                onTable(r, '$calling seed $seed floor ${r.floor}'));
      }
    }
  }

  test('the step up: +2 at least, a real step, never over a piece as good', () {
    TowerRun? treasure;
    tables((r, _) {
      final node = descentNodeOf(r);
      if (node?.kind == DescentNodeKind.treasure &&
          node!.depth >= descentTreasureDepth) {
        treasure ??= r;
      }
    }, descent: true, seeds: 4);
    final run = treasure!;
    final random = Random(27);
    final gear = {
      for (final s in _slots)
        s: [
          for (final e in data.items.entries)
            if ((e.value as Map)['equipSlot'] == s &&
                (e.value as Map)['isEquippable'] == true)
              e.key,
        ]..sort(),
    };
    final all = [for (final ids in gear.values) ...ids];
    var stepped = 0, spared = 0;
    for (var i = 0; i < 4000; i++) {
      // Any hero: each slot empty or worn with any piece of the game.
      final hero = towerHeroOf(run, data);
      hero.ownedItemIds.clear();
      for (final s in _slots) {
        hero.equippedBySlot.remove(s);
        if (random.nextInt(4) > 0) {
          final id = gear[s]![random.nextInt(gear[s]!.length)];
          hero.equippedBySlot[s] = id;
          hero.ownedItemIds.add(id);
        }
      }
      final up = descentTreasureUpgradeOf(hero, data.items);
      // Any table: three cards, gear or not.
      final cards = [
        for (var k = 0; k < 3; k++)
          random.nextInt(5) == 0
              ? const TowerReward(TowerRewardKind.purse)
              : TowerReward(TowerRewardKind.gear,
                  id: all[random.nextInt(all.length)]),
      ];
      final dealt = descentTreasureCards(run, data, hero, cards);
      expect(dealt, hasLength(cards.length));
      final changed = [
        for (var k = 0; k < cards.length; k++)
          if (!identical(dealt[k], cards[k])) k,
      ];
      final said = 'hero ${hero.equippedBySlot}, step up $up';
      if (up != null) {
        final slot = '${(data.items[up] as Map)['equipSlot']}';
        expect(plus(up), greaterThanOrEqualTo(2), reason: said);
        expect(plus(up), greaterThan(plus(hero.equippedBySlot[slot])),
            reason: said);
        for (final s in _slots) {
          expect(max(1, plus(hero.equippedBySlot[slot])),
              lessThanOrEqualTo(max(1, plus(hero.equippedBySlot[s]))),
              reason: '$said: the slot worn least');
        }
      }
      if (changed.isEmpty) {
        spared++;
        expect(
            up == null ||
                cards.every((c) => c.id == up || plus(c.id) >= plus(up)) ||
                cards.any((c) => c.id == up),
            isTrue,
            reason: '$said: held back with a worse card on the table');
        continue;
      }
      stepped++;
      expect(changed, hasLength(1), reason: said);
      expect(dealt[changed.single].id, up, reason: said);
      final gone = cards[changed.single];
      expect(
          gone.kind != TowerRewardKind.gear || plus(gone.id) < plus(up), isTrue,
          reason: '$said in place of ${gone.id} (+${plus(gone.id)})');
    }
    expect(stepped, greaterThan(1000));
    expect(spared, greaterThan(100));
  });

  test('the two plain pieces: a deep Treasure of today\'s descents only', () {
    bool holds(TowerRun r) =>
        jsonEncode(r.offer.map((c) => c.id).toList())
            .contains('descent_plain') ||
        jsonEncode(r.stallOffer.map((c) => c.id).toList())
            .contains('descent_plain');
    var deep = 0;
    tables((r, where) {
      if (!holds(r)) return;
      final node = descentNodeOf(r);
      expect(node?.kind, DescentNodeKind.treasure, reason: where);
      expect(node!.depth, greaterThanOrEqualTo(descentTreasureDepth),
          reason: where);
      deep++;
    }, descent: true);
    expect(deep, greaterThan(0), reason: 'the guard sees them');
    tables((r, where) => expect(holds(r), isFalse, reason: 'Tower, $where'),
        descent: false);
    tables((r, where) => expect(holds(r), isFalse, reason: 'rules 34, $where'),
        descent: true, rules: towerTreasureRules - 1);
  });

  test('no other table of the game names them, and nothing forges them', () {
    for (final f in Directory('assets')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) =>
            f.path.endsWith('.json') && !f.path.endsWith('items.json'))) {
      final text = f.readAsStringSync();
      for (final id in _plain) {
        expect(text.contains('"$id"'), isFalse, reason: '$id in ${f.path}');
      }
    }
    for (final id in _plain) {
      final item = data.items[id] as Map<String, dynamic>;
      expect(item['descentOnly'], isTrue, reason: id);
      expect('${item['craftedAt'] ?? ''}', isEmpty, reason: id);
    }
    expect({
      for (final e in data.items.entries)
        if ((e.value as Map)['descentOnly'] == true) e.key
    }, _plain);
  });
}
