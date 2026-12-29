// The Tower's Spells tab with no spell known (v2.10.333): the empty state.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';

import 'support/fonts.dart';
import 'support/tower_screens_152.dart';
import 'support/tower_panel.dart';

void main() {
  testWidgets('the Spells tab says so when no spell is known', (tester) async {
    await tester.runAsync(loadAppFonts);
    final run = climb152(5).copyWith(floor: 5, taken: {});
    final rig = Rig152(tester, '/tmp/ux_spells_empty', AppLanguage.en);
    rig.listen();
    await rig.boot(runPrefs152(run), size: const Size(412, 892), fightSeed: 7);
    await rig.openTower();
    await rig.settle(30);
    await openTowerTab(tester, 'spells');
    await rig.settle(30);
    expect(find.byKey(const Key('tower_spells_empty')), findsOneWidget);
    expect(rig.errors, isEmpty);
  });
}
