// Clan rank 4's oath at the start (the December review, v2.10.45x): the
// start screen offers, and the climb keeps, the ranked clans of the climb's
// own pool (towerStartOathsFor). Before, the sheet read the record's clans:
// an oath picked there could be dropped by the climb, and the hero's own
// clans were never offered.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_clans_open.dart';
import 'package:narrative_data_app/data/tower/tower_oath_terms.dart'
    show towerOathsSetAside;
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();
  // Every clan far past rank 4; the record owns no clan (the shop no longer
  // sells them).
  final progress = TowerProgress(favour: {for (final c in towerClans) c: 1000});

  test("every hero is offered exactly its own pool's ranked clans", () {
    for (final race in ['human', 'elf', 'dwarf', 'orc', 'voidkin']) {
      for (final calling in ['warrior', 'mage', 'rogue', 'cleric', 'ranger']) {
        final pool = towerStartPoolFor(progress, race, calling, data);
        expect(
            towerStartOathsFor(progress, race, calling, data),
            [
              for (final c in towerClans)
                // Rules 38 sets some oaths aside (the Penitents').
                if (pool.contains(c) &&
                    !(towerRulesLive >= towerOathTermsRules &&
                        towerOathsSetAside.contains(c)))
                  c
            ],
            reason: '$race $calling');
        expect(pool, isNotEmpty, reason: '$race $calling');
      }
    }
  });

  test('no rank, no oath; the switch off, none', () {
    expect(towerStartOathsFor(const TowerProgress(), 'elf', 'rogue', data),
        isEmpty);
    expect(towerStartOathsFor(progress, 'elf', 'rogue', data, ranked: false),
        isEmpty);
  });
}
