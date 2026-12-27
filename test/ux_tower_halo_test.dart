// The rarity as a smoky halo round a card (v2.10.196): none for the common,
// a tint for each step up, the legendary breathing; the cream pouch backs and
// the skill and gift cards wear it.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/screens/tower/tower_halo.dart';

void main() {
  test('the common has no halo, each step up has its own tint', () {
    expect(towerHaloTint(null), isNull);
    expect(towerHaloTint(0), isNull);
    expect(towerHaloShadows(0), isEmpty);
    final tints = {for (var i = 1; i <= 4; i++) towerHaloTint(i)};
    expect(tints.length, 4);
    expect(tints, isNot(contains(null)));
    for (var i = 1; i <= 4; i++) {
      // Smoke first (dark, no tint), then the tinted layers; no hard rim.
      final shadows = towerHaloShadows(i);
      expect(shadows.length, 3);
      expect(shadows.first.color.a, lessThan(0.6));
      for (final s in shadows) {
        expect(s.blurRadius, greaterThanOrEqualTo(30));
        expect(s.spreadRadius, lessThanOrEqualTo(2));
      }
    }
  });

  testWidgets('a common card is left as it is; a legendary one breathes', (
    tester,
  ) async {
    const child = SizedBox(width: 40, height: 60, key: Key('c'));
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: TowerHalo(index: 0, child: child),
      ),
    );
    expect(find.byType(DecoratedBox), findsNothing);
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: TowerHalo(index: 4, child: child),
      ),
    );
    BoxDecoration deco() =>
        (tester.widget<DecoratedBox>(find.byType(DecoratedBox)).decoration)
            as BoxDecoration;
    final a = deco().boxShadow!.first.color;
    await tester.pump(const Duration(milliseconds: 1300));
    final b = deco().boxShadow!.first.color;
    expect(a, isNot(b));
    await tester.pumpWidget(const SizedBox());
  });
}
