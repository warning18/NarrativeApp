// The STARTERS / PASSIVES strip wraps onto more rows instead of scrolling
// sideways (QA's L3, a mage at 412 wide): every chip is inside the screen.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/drawer_rime.dart';
import 'package:narrative_data_app/widgets/rime_passives.dart';

void main() {
  for (final width in [360.0, 412.0]) {
    testWidgets('every starter and passive chip fits a $width wide screen',
        (tester) async {
      tester.view.physicalSize = Size(width, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(
          home: Material(
              child: Padding(
        padding: const EdgeInsets.all(12),
        child: RimePassivesStrip(
          skills: DrawerRimeSkill.values.toSet(),
          title: 'PASSIVES',
          nameOf: (s) => s.name,
          onTap: (_) {},
          starters: DrawerStarter.values,
          startersTitle: 'STARTERS',
          starterNameOf: (s) => s.name,
          onStarterTap: (_) {},
        ),
      ))));
      final keys = [
        for (final s in DrawerStarter.values) 'drawer_starter_${s.name}',
        for (final s in DrawerRimeSkill.values) 'rime_passive_${s.name}',
      ];
      for (final k in keys) {
        final r = tester.getRect(find.byKey(Key(k)));
        expect(r.left, greaterThanOrEqualTo(0), reason: k);
        expect(r.right, lessThanOrEqualTo(width), reason: k);
      }
      expect(find.byType(SingleChildScrollView), findsNothing,
          reason: 'no swipe');
    });
  }
}
