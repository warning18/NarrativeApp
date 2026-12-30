// Rules 35 (2.10.539, the user's yes of 27 December 2026): from depth 7 a
// descent's Treasure holds a step up for the slot worn least, never below
// +2, never in place of a piece as good; its two plain pieces (the Delver's
// Helm and Boots) are the Descent's own, never drawn in the story, a shop or
// the Tower. Measured in docs/simulation/descent-gear.md.
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/combat/loot_box.dart';
import 'package:narrative_data_app/data/tower/descent_map.dart';
import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_descent.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_levelup_loot.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();
  const plain = {'descent_plain_helm', 'descent_plain_boots'};

  TowerRun descent(int rules) => descentStart(
      seed: 7,
      raceId: 'human',
      professionId: 'warrior',
      rules: rules,
      data: data);

  test('a descent begun on rules 35 takes the Treasure rule, not before', () {
    expect(towerTreasureRules, 35);
    expect(towerRulesLive, 38);
    expect(towerRulesMax, 38);
    expect(descent(35).treasureRule, isTrue);
    expect(descent(33).treasureRule, isFalse);
    expect(TowerRun.fromJson(descent(35).toJson()).treasureRule, isTrue);
    final old = descent(35).toJson()..remove('treasureRule');
    expect(TowerRun.fromJson(old).treasureRule, isFalse);
    // A Tower climb never has it.
    expect(
        towerStart(
                seed: 7,
                raceId: 'human',
                professionId: 'warrior',
                data: data,
                rules: 35)
            .treasureRule,
        isFalse);
  });

  test('the two plain pieces are +2 armour and nothing else', () {
    for (final id in plain) {
      final item = data.items[id] as Map<String, dynamic>;
      expect(item['descentOnly'], isTrue, reason: id);
      expect(item['armor'], 2, reason: id);
      expect(item['attackDamage'], 0, reason: id);
      for (final k in ['itemName', 'itemName_fr', 'description']) {
        expect('${item[k]}', isNotEmpty, reason: '$id $k');
      }
    }
  });

  test('no chest of any chapter or tier draws them', () {
    for (var chapter = 1; chapter <= 8; chapter++) {
      for (final tier in ChestTier.values) {
        final weights =
            gearWeightsFor(LootContext(chapter: chapter), data.items, tier);
        expect(weights.keys.toSet().intersection(plain), isEmpty,
            reason: 'chapter $chapter $tier');
      }
    }
  });

  test('the step up is never below +2: an empty head gets the plain helm', () {
    final hero = towerHeroOf(descent(35), data);
    hero.equippedBySlot.remove('Head');
    expect(descentTreasureUpgradeOf(hero, data.items), 'descent_plain_helm');
    // Worn and owned: the next slot worn least gets its step.
    hero
      ..equippedBySlot['Head'] = 'descent_plain_helm'
      ..ownedItemIds.add('descent_plain_helm');
    final next = descentTreasureUpgradeOf(hero, data.items);
    expect(next, isNot('descent_plain_helm'));
    if (next != null) {
      final item = data.items[next] as Map<String, dynamic>;
      expect(((item['armor'] as num?) ?? 0) >= 2, isTrue, reason: next);
    }
  });

  test('a deep Treasure\'s gear table holds the step up', () {
    var checked = 0;
    for (var seed = 1; seed <= 12; seed++) {
      playTowerRun(
          seed: seed,
          data: data,
          professionId: 'warrior',
          rules: 35,
          descent: true,
          progress: towerAllUnlocked,
          onTable: (r, i) {
            final node = descentNodeOf(r);
            if (node == null ||
                node.kind != DescentNodeKind.treasure ||
                node.depth < descentTreasureDepth ||
                // The gear pouch's cards (the rule's pouch).
                r.pouch != 'gear') {
              return;
            }
            final hero = towerHeroOf(r, data);
            final up = descentTreasureUpgradeOf(hero, data.items);
            if (up == null) return;
            checked++;
            int n(String id) {
              final m = data.items[id] as Map<String, dynamic>? ?? const {};
              final a = (m['armor'] as num?)?.toInt() ?? 0;
              final d = (m['attackDamage'] as num?)?.toInt() ?? 0;
              return a > d ? a : d;
            }

            // The step up is dealt, unless every card is a piece as good
            // (never in place of one).
            expect(
                r.offer.any((c) => c.id == up) ||
                    r.offer.every((c) =>
                        c.kind == TowerRewardKind.gear && n(c.id) >= n(up)),
                isTrue,
                reason: 'seed $seed depth ${node.depth}');
          });
    }
    expect(checked, greaterThan(0));
  });
}
