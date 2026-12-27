// #1854: the Carver cannot cast a spell in a Tower or Descent fight (its
// Fury row stands where the mana row and its Spells button are), so no
// spell card is dealt to it and the bot's Carver knows none; a caster
// still gets them. Rules 27: a climb begun before keeps its deal.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();

  test("only the Tower's Carver, on rules 27 and up, casts no spell", () {
    expect(towerCastsSpells('warrior', towerRulesLive), isFalse);
    // A climb begun on rules 26 keeps its deal (new climbs only).
    expect(towerCastsSpells('warrior', towerCarverNoSpellsRules - 1), isTrue);
    expect(towerCastsSpells('warrior', towerCarverRules - 1), isTrue);
    for (final c in ['mage', 'rogue', 'cleric', 'ranger']) {
      expect(towerCastsSpells(c, towerRulesLive), isTrue, reason: c);
    }
  });

  test(
    'a Carver climb is never dealt a spell and knows none; a Drawer does',
    () {
      var mageSpells = 0, carverClimbs = 0;
      for (final (calling, descent) in [
        ('warrior', false),
        ('warrior', true),
        ('mage', false),
      ]) {
        for (var seed = 1; seed <= 25; seed++) {
          // A Descent climb runs on rules before the Carver's: its warrior
          // keeps the mana row and its spells (EncounterModifiers.towerCarver).
          void check(TowerRun run) {
            if (towerCastsSpells(run.professionId, run.rules)) return;
            expect(
              run.offer.where((c) => c.kind == TowerRewardKind.spell),
              isEmpty,
              reason: 'seed $seed floor ${run.floor}',
            );
          }

          final run = playTowerRun(
            seed: seed,
            data: data,
            professionId: calling,
            progress: towerAllUnlocked,
            descent: descent,
            onTable: (r, _) => check(r),
          );
          final hero = towerHeroOf(run, data);
          if (!towerCastsSpells(run.professionId, run.rules)) {
            carverClimbs++;
            expect(hero.knownSpells, isEmpty, reason: 'seed $seed');
            expect(
              [
                ...run.taken.values,
                for (final cards in run.levelUps.values) ...cards.nonNulls,
              ].where((c) => c.kind == TowerRewardKind.spell),
              isEmpty,
              reason: 'seed $seed',
            );
          } else if (calling == 'mage') {
            mageSpells += hero.knownSpells.length;
          }
        }
      }
      expect(carverClimbs, 25, reason: 'the Tower Carver climbs');
      expect(mageSpells, greaterThan(0));
    },
  );
  test('a new climb is on rules 27 or later; a climb on 26 keeps its Carver\'s spells', () {
    expect(
      playTowerRun(
        seed: 1,
        data: data,
        professionId: 'warrior',
        progress: towerAllUnlocked,
      ).rules,
      greaterThanOrEqualTo(towerCarverNoSpellsRules),
    );
    // On rules 26 the Carver is still dealt spells and learns some.
    var dealt = 0;
    for (var seed = 1; seed <= 25; seed++) {
      final run = playTowerRun(
        seed: seed,
        data: data,
        professionId: 'warrior',
        progress: towerAllUnlocked,
        rules: towerCarverNoSpellsRules - 1,
        onTable: (r, _) => dealt += r.offer
            .where((c) => c.kind == TowerRewardKind.spell)
            .length,
      );
      expect(run.rules, towerCarverNoSpellsRules - 1);
    }
    expect(dealt, greaterThan(0), reason: 'rules 26 deals the Carver spells');
  });
}
