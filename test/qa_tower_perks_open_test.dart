// QA guard (played by hand on 2.10.411): a new player who buys everything the
// Marks shop sells must reach the Perks ("Buy every Unlock to open them").
// The clans and the callings opened to everyone and left the shop, but
// TowerProgress.treeFull still asks for them, so the eight perks and the
// trims stayed sealed for good on every new save. (The older shop guard
// started from a save that already owned everything.)
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_clans_open.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';

void main() {
  test('a new player can buy every unlock on sale and then a perk', () {
    var p = const TowerProgress(marks: 5000, bestFloor: 12, runs: 5);
    for (var round = 0; round < towerUnlocks.length; round++) {
      for (final u in towerUnlocks) {
        if (towerUnlockOffered(u) && p.canBuy(u.id)) p = p.buy(u.id);
      }
    }
    final left = [
      for (final u in towerUnlocks)
        if (!p.unlocked.contains(u.id)) u.id,
    ];
    expect(p.treeFull, isTrue,
        reason: 'everything on sale is bought, yet the Perks stay sealed: '
            'still asked for and not sold: $left');
    expect(p.canBuyPerk('purse'), isTrue);
  }, skip: 'waits for #1740');
}
