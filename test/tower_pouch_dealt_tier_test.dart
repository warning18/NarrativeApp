// towerPouchDealtTierOf: the tier a loot pouch's cards are really dealt at,
// read for its look before it is opened (UX's "better pouch").
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/data/tower/tower_pouch.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart'
    show towerEventsLive;

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();
  TowerRun climb(String calling) => towerStart(
      seed: 3,
      raceId: 'human',
      professionId: calling,
      clanId: 'vigil',
      unlocksOwned: 0,
      events: towerEventsLive,
      data: data);
  TowerPouch pouch(TowerPouchKind kind, int tier) =>
      TowerPouch(kind: kind, id: kind.name, tier: tier);

  test('each loot pouch at the tier it deals, a warrior a tier under', () {
    for (final calling in ['mage', 'warrior']) {
      final run = climb(calling);
      final drop = towerGearPouchFirstDropOf(calling);
      expect(drop, calling == 'warrior' ? 1 : 0);
      for (var tier = 0; tier <= 4; tier++) {
        int under(int d) => (tier - d).clamp(0, tier);
        expect(towerPouchDealtTierOf(run, pouch(TowerPouchKind.gear, tier)),
            under(drop));
        // The Supplies' piece, a warrior's a tier under (its bundles at the
        // table's): the seal true for the whole pouch.
        expect(towerPouchDealtTierOf(run, pouch(TowerPouchKind.supplies, tier)),
            under(drop));
        expect(towerPouchDealtTierOf(run, pouch(TowerPouchKind.purse, tier)),
            under(towerPurseGearDrop > drop ? towerPurseGearDrop : drop));
      }
    }
  });

  test('no tier for a Gamble or a clan pouch', () {
    final run = climb('mage');
    expect(towerPouchDealtTierOf(run, pouch(TowerPouchKind.gamble, 3)), isNull);
    expect(
        towerPouchDealtTierOf(
            run, const TowerPouch(kind: TowerPouchKind.clan, id: 'vigil')),
        isNull);
  });
}
