// The mage plays the Drawer: its pool starts empty on the mana meter, which
// reads plain Mana (no Ash Well label) with the pool's pips.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fight_markers_harness.dart';

void main() {
  testWidgets('a mage sees the pool start empty, not the Ash Well', (
    tester,
  ) async {
    await enterFight(tester, 'mage');
    expect(find.byKey(const Key('ash_well_label')), findsNothing);
    expect(find.byKey(const Key('pool_meter')), findsOneWidget);
    expect(find.byKey(const Key('fury_notch_0')), findsNothing);
  });
}
