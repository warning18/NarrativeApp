// A loot table's pouches hold what they say (#1978, QA's issue: on floor 28 a
// Carver's gear pouch opened empty, and from depth 13 the Descent's held
// fewer): the Gear pouch its pieces (the table's cards less the calling's
// fewer), the Supplies its one piece, the Purse its pieces, on every loot
// floor the bot reaches with every unlock, in the Tower and the Descent, late
// in a climb when the hero owns most of the gear. The fallback
// (towerGearPouchFallback) draws a piece from the table's tier, then the
// tiers above, then below, when its own tier holds none.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_pouch.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart'
    show TowerRewardKind;
import 'package:narrative_data_app/data/tower/tower_rules4.dart'
    show towerLootCardsOf;

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();

  for (final descent in [false, true]) {
    test('every loot pouch holds its pieces (${descent ? 'Descent' : 'Tower'})',
        () {
      debugGearFallback.clear();
      var opened = 0, late = 0;
      final short = <String>[];
      for (var seed = 1; seed <= 150; seed++) {
        playTowerRun(
            seed: seed,
            data: data,
            descent: descent,
            progress: towerAllUnlocked,
            pouchChoice: (run, pouches, bot) {
              for (var i = 0; i < pouches.length; i++) {
                final want = switch (pouches[i].kind) {
                  TowerPouchKind.gear => towerLootCardsOf(run) -
                      towerGearPouchFewerOf(run.professionId),
                  TowerPouchKind.supplies => towerSuppliesGear ? 1 : 0,
                  TowerPouchKind.purse => towerPursePieces,
                  _ => -1,
                };
                if (want < 0) continue;
                final offer = towerOpenPouch(run, data, i).offer;
                final got =
                    offer.where((c) => c.kind == TowerRewardKind.gear).length;
                opened++;
                if (run.floor >= 13) late++;
                if (offer.isEmpty || got < want) {
                  short.add('seed $seed ${run.professionId} floor '
                      '${run.floor} ${pouches[i].kind.name}: $got of $want');
                }
              }
              return bot;
            });
      }
      expect(short, isEmpty, reason: short.take(10).join('; '));
      // The fallback did deal (late floors), never a Rare or a Relic from over
      // the table's own tier (QA's check).
      expect(debugGearFallback['up'] ?? 0, greaterThan(0));
      expect(debugGearFallback['rareOver'], isNull);
      expect(opened, greaterThan(500));
      expect(late, greaterThan(100), reason: 'late floors reached');
    }, timeout: const Timeout(Duration(minutes: 10)));
  }

  test('without the fallback the pouches come short (the guard bites)', () {
    towerGearPouchFallback = TowerGearFallback.none;
    addTearDown(() => towerGearPouchFallback = TowerGearFallback.up);
    var short = 0;
    for (var seed = 1; seed <= 40 && short == 0; seed++) {
      playTowerRun(
          seed: seed,
          data: data,
          descent: true,
          progress: towerAllUnlocked,
          pouchChoice: (run, pouches, bot) {
            final i = pouches.indexWhere((p) => p.kind == TowerPouchKind.gear);
            if (i >= 0) {
              final got = towerOpenPouch(run, data, i)
                  .offer
                  .where((c) => c.kind == TowerRewardKind.gear)
                  .length;
              if (got <
                  towerLootCardsOf(run) -
                      towerGearPouchFewerOf(run.professionId)) {
                short++;
              }
            }
            return bot;
          });
    }
    expect(short, greaterThan(0));
  });
}
