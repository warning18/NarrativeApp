// The merchants' names stay inside the page at 320 px in French (#1842: the
// smith's "Forgeron" ran off the right edge): every stall's box, name
// included, lies within the screen when both stalls are open.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/tower/tower_market_screen.dart';

import 'support/fonts.dart';
import 'support/tower_screens_152.dart';

void main() {
  setUp(() => towerMarketScreenOn = true);
  tearDown(() => towerMarketScreenOn = false);

  testWidgets('French at 320 px: the trader and the smith, names inside',
      (tester) async {
    await tester.runAsync(loadAppFonts);
    final run =
        climb152(5).copyWith(floor: 21, store: 20, coins: 40, health: 20);
    final rig = Rig152(tester, '/tmp/ux_market_320', AppLanguage.fr);
    rig.listen();
    await rig.boot(runPrefs152(run), size: const Size(320, 640), fightSeed: 7);
    await rig.openTower();
    await rig.settle(30);
    await tester.pump(const Duration(seconds: 2));
    for (final k in ['tower_stall_0', 'tower_stall_1']) {
      expect(find.byKey(Key(k)), findsOneWidget, reason: k);
      final r = tester.getRect(find.byKey(Key(k)));
      expect(r.left, greaterThanOrEqualTo(0), reason: '$k left');
      expect(r.right, lessThanOrEqualTo(320), reason: '$k right: $r');
    }
    expect(find.text('Forgeron'), findsOneWidget);
  });
}
