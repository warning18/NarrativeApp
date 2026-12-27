// The Tower's floor win shows the packets the next page offers (528): what the
// launcher reads at the win (towerPouchesOf on the run the fight left) is the
// very list the page shows once the run is saved and loaded, whatever the
// floor deals: three pouches, a Gamble one, gear, or none; a level-up taken
// between the two changes nothing; and the win's hold is never under 0.6 s.
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/data/tower/tower_pouch.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/screens/fight/fight_win_hold.dart'
    show towerWinHold;
import 'package:narrative_data_app/screens/tower/tower_packet.dart'
    show towerPacketAssetOf;

import 'support/tower_guard_runs.dart';

List<String> _pictures(TowerRun run) => [
      for (final p in towerPouchesOf(run, guardData)) towerPacketAssetOf(p),
    ];

void main() {
  test('the win shows the very packets of the next page, floor by floor', () {
    var withPackets = 0, withNone = 0, withGamble = 0;
    for (var seed = 1; seed < 9; seed++) {
      for (var floor = 1; floor < 30; floor++) {
        final won = guardWon(guardClimb(seed), floor);
        final atWin = _pictures(won);
        // The page reads the saved run, loaded again.
        final page = _pictures(TowerRun.fromJson(won.toJson()));
        expect(atWin, page, reason: 'seed $seed floor $floor');
        // A level-up taken between the two (the saved run holds it) leaves
        // the table of the win alone.
        final leveled = won.copyWith(
          levelUps: {...won.levelUps, floor: const []},
        );
        expect(_pictures(leveled), page, reason: 'seed $seed floor $floor');
        if (atWin.isEmpty) {
          withNone++;
        } else {
          withPackets++;
        }
        if (towerPouchesOf(
          won,
          guardData,
        ).any((p) => p.kind == TowerPouchKind.gamble)) {
          withGamble++;
        }
      }
    }
    // Both kinds of floor were met, so the test checks something.
    expect(withPackets, greaterThan(0));
    expect(withNone, greaterThan(0));
    expect(withGamble, greaterThan(0));
  });

  test('the win holds at least 0.6 s, at every speed', () {
    // Normal pace (1.5) and the dice at 1x: 1.2 s.
    expect(towerWinHold(1.5, 1).inMilliseconds, 1200);
    // Slow pace holds longer, Fast shorter.
    expect(towerWinHold(2, 1), greaterThan(towerWinHold(1.5, 1)));
    expect(towerWinHold(1, 1), lessThan(towerWinHold(1.5, 1)));
    // 2x and 4x dice: the floor of 0.6 s.
    expect(towerWinHold(1.5, 2).inMilliseconds, 600);
    expect(towerWinHold(1.5, 4).inMilliseconds, 600);
    expect(towerWinHold(0.5, 4).inMilliseconds, 600);
  });
}
