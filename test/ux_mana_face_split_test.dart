// The mage's Mana face: the die says what pours now and what comes at
// confirm ("+1 (+1)"), so the meter and the label agree (QA #1671).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/combat/drawer_core.dart';

import 'drawer_core_harness.dart';
import 'skill_fight_harness.dart' show pumpUntil, settle, shows, tapWhenEnabled;

void main() {
  testWidgets('Drawer Mana face shows +now (+at confirm)', (tester) async {
    drawerStartersOverride = false;
    await enterDrawerFight(
      tester,
      faceValue: 1,
      size: const Size(412, 860),
      wisdom: 3,
    );
    await tapWhenEnabled(tester, 'Roll Dice');
    await pumpUntil(tester, () => shows('Confirm'));
    await settle(tester);
    await tester.pump(const Duration(seconds: 1));
    expect(find.byKey(const Key('mana_face_split')), findsOneWidget);
    expect(find.text('+1 (+1)'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
  });
}
