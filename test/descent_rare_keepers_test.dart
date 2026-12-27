// The Green Descent's rare merchants (v2.10.452, the manager's call on the
// measurement FA10K: the rare keepers alone at the trader's stop, every cell
// within 0.5 of none, the Hooded Stranger left out): a new descent's shop
// stop may be kept by a rare merchant, on rules 23's draw; a descent begun
// before keeps none; the Stranger never sits in a descent.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_descent.dart';
import 'package:narrative_data_app/data/tower/tower_events.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();

  test(
      'a new descent meets the rare keepers, an old one none, never the '
      'Stranger', () {
    var kept = 0, stalls = 0;
    for (var seed = 1; seed <= 300; seed++) {
      final fresh = descentStart(
        seed: seed,
        raceId: 'human',
        professionId: 'mage',
        data: data,
      );
      expect(fresh.descentGate, isTrue);
      final old = TowerRun.fromJson({...fresh.toJson()}..remove('descentGate'));
      for (var depth = 1; depth <= 24; depth++) {
        TowerRun shop(TowerRun run) =>
            run.copyWith(descentStops: {depth: 'shop:0'});
        stalls++;
        if (towerRareKeeperAt(shop(fresh), depth) != null) kept++;
        expect(
          towerRareKeeperAt(shop(old), depth),
          isNull,
          reason: 'seed $seed depth $depth: a descent begun before',
        );
        expect(
          towerStrangerAt(shop(fresh), depth),
          isFalse,
          reason: 'seed $seed depth $depth: never the Stranger',
        );
      }
    }
    // Rules 23's share: a few percent of the stalls, never most of them.
    expect(kept, greaterThan(0));
    expect(kept / stalls, lessThan(0.2));
  });
}
