import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/data/tower/tower_oath_live.dart';
import 'package:narrative_data_app/data/tower/tower_oath_terms.dart';

void main() {
  test('Vigil costs 2/3/4 by step, the view says so', () {
    for (final (step, cost) in [(1, 2), (2, 3), (3, 4)]) {
      final t = TowerOathTerms.of(TowerOath.vigil, step);
      expect(t.hitLess, cost);
      final v = t.view();
      expect(v.costFigure, cost);
      expect(v.nextCostFigure, step < 3 ? cost + 1 : null);
    }
  });

  test('Mire opens on 3 poison and stacks to 4 on a foe', () {
    final t = TowerOathTerms.of(TowerOath.mire, 1);
    expect(t.startPoison, 3);
    expect(t.view().mireCap, 4);
    expect(oathMirePoisonAfter(0, 1), 1);
    expect(oathMirePoisonAfter(1, 1), 2);
    expect(oathMirePoisonAfter(3, 2), 4);
    expect(oathMirePoisonAfter(4, 3), 4);
    // A hit never lays less than its own poison.
    expect(oathMirePoisonAfter(0, 3), 3);
    expect(TowerOathTerms.of(TowerOath.vigil, 1).view().mireCap, isNull);
  });

  test('the live look reads the tally, and only its own oath\'s figures', () {
    final tally = TowerOathTally()
      ..riposte(3)
      ..riposte(2)
      ..vigil(1)
      ..vigil(2)
      ..mireLast = 4;
    expect(tally.riposteLast, 2);
    expect(tally.riposteTotal, 5);
    expect(tally.vigilLast, 2);
    expect(tally.vigilTotal, 3);

    final crows = TowerOathLive.of(TowerOathTerms.of(TowerOath.crows, 2), tally,
        momentum: 5, holdsLeft: 1);
    expect(crows.step, 2);
    expect(crows.momentum, 5);
    expect(crows.holdsLeft, 1);
    expect(crows.holds, oathCrowsHolds[1]);
    expect(crows.mireCap, isNull);

    final compact = TowerOathLive.of(
        TowerOathTerms.of(TowerOath.compact, 1), tally,
        momentum: 5, holdsLeft: 1, store: 4.75);
    expect(compact.riposteReady, 4);
    expect(compact.riposteLast, 2);
    expect(compact.riposteTotal, 5);
    expect(compact.momentum, 0);
    expect(compact.holdsLeft, 0);

    final mire = TowerOathLive.of(TowerOathTerms.of(TowerOath.mire, 3), tally,
        momentum: 0, holdsLeft: 0);
    expect(mire.step, 3);
    expect(mire.mireLast, 4);
    expect(mire.mireCap, 4);
  });
}
