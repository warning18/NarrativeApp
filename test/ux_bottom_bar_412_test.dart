// The mage's bottom bar at 412 wide (the user's pick, 18 December; QA's L3:
// nothing cut, nothing to swipe): the meter, the starter glyphs and the one
// Spells button sit inside the screen on one row, and the list the button
// opens holds every spell, each with its (i), above the row. One fight per
// file.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/drawer_core.dart';
import 'package:narrative_data_app/combat/drawer_rime.dart';

import 'drawer_core_harness.dart';
import 'skill_fight_harness.dart' show settle;

void main() {
  testWidgets('the bottom bar fits 412 wide: one row, one Spells button', (
    tester,
  ) async {
    drawerCoreOverride = true;
    drawerRimeOverride = true;
    drawerStartersOverride = true;
    addTearDown(() {
      drawerCoreOverride = null;
      drawerRimeOverride = null;
      drawerStartersOverride = null;
    });
    await enterDrawerFight(tester, faceValue: 2, size: const Size(412, 860));
    const width = 412.0;
    for (final k in ['starter_glyphs', 'spells_button']) {
      final r = tester.getRect(find.byKey(Key(k)));
      expect(r.left, greaterThanOrEqualTo(0), reason: k);
      expect(r.right, lessThanOrEqualTo(width), reason: k);
    }
    final glyphs = tester.getRect(find.byKey(const Key('starter_glyphs')));
    final button = tester.getRect(find.byKey(const Key('spells_button')));
    expect(
      (glyphs.center.dy - button.center.dy).abs(),
      lessThan(14),
      reason: 'the glyphs and the button share one row',
    );

    await tester.tap(find.byKey(const Key('spells_button')));
    await settle(tester);
    expect(find.byKey(const Key('spells_panel')), findsOneWidget);
    final rows = find.byWidgetPredicate(
      (w) =>
          w.key is ValueKey &&
          '${(w.key as ValueKey).value}'.startsWith('spell_row_'),
    );
    expect(rows, findsAtLeastNWidgets(2));
    final panel = tester.getRect(find.byKey(const Key('spells_panel')));
    expect(panel.left, greaterThanOrEqualTo(0));
    expect(panel.right, lessThanOrEqualTo(width));
    expect(
      panel.bottom,
      lessThanOrEqualTo(button.top),
      reason: 'the list stays above the row: the Roll button is free',
    );
    expect(
      find.byWidgetPredicate(
        (w) =>
            w.key is ValueKey &&
            '${(w.key as ValueKey).value}'.startsWith('spell_info_'),
      ),
      findsNWidgets(rows.evaluate().length),
    );
    await tester.tapAt(const Offset(206, 60));
    await settle(tester);
    expect(
      find.byKey(const Key('spells_panel')),
      findsNothing,
      reason: 'a tap outside closes it',
    );
    await tester.pump(const Duration(seconds: 2));
  });
}
