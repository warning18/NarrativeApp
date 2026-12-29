// A pouch's told tier (towerPouchDealtTierOf, the seal UX draws on it)
// promises its best piece (the Manager's call), and holds for its gear: every
// piece of every Supplies and Purse pouch, and the
// Gear pouch's first piece, is dealt at the told tier or above, for every
// calling, in the Tower and the Descent, with every unlock, but for the last
// resort of #1978 (no piece left at or above the table's tier: a full pouch
// matters more, the Manager's call), counted apart.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_pouch.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();

  for (final descent in [false, true]) {
    test(
        'the seal promises the pouch\'s best piece and holds for its gear '
        '(${descent ? 'Descent' : 'Tower'})', () {
      var pieces = 0, under = 0, lastResort = 0, laterUnder = 0;
      final callings = <String>{};
      final bad = <String>[];
      for (var seed = 1; seed <= 150; seed++) {
        playTowerRun(
            seed: seed,
            data: data,
            descent: descent,
            progress: towerAllUnlocked,
            pouchChoice: (run, pouches, bot) {
              for (var i = 0; i < pouches.length; i++) {
                final told = towerPouchDealtTierOf(run, pouches[i]);
                if (told == null) continue;
                final before = debugGearFallback['underTold'] ?? 0;
                towerOpenPouch(run, data, i);
                final resort = (debugGearFallback['underTold'] ?? 0) - before;
                final tiers = [...debugGearTiersDealt];
                callings.add(run.professionId);
                for (var k = 0; k < tiers.length; k++) {
                  pieces++;
                  if (tiers[k] >= told) continue;
                  // The Gear pouch's later pieces are a tier under its first
                  // by design (towerGearPouchTierDrop), read apart.
                  if (pouches[i].kind == TowerPouchKind.gear && k > 0) {
                    laterUnder++;
                    continue;
                  }
                  under++;
                  if (under <= resort + lastResort) continue;
                  bad.add('seed $seed ${run.professionId} floor ${run.floor} '
                      '${pouches[i].kind.name} told $told, piece $k at '
                      '${tiers[k]}');
                }
                lastResort += resort;
              }
              return bot;
            });
      }
      expect(bad, isEmpty, reason: bad.take(8).join('; '));
      expect(callings, hasLength(5));
      expect(pieces, greaterThan(1000));
      // ignore: avoid_print
      print('${descent ? 'Descent' : 'Tower'}: $pieces pieces, $lastResort '
          'last resort, $laterUnder later Gear pieces a tier under');
    }, timeout: const Timeout(Duration(minutes: 10)));
  }
}
