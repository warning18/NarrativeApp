// The table's confirm step keeps Change and Confirm pinned at the foot,
// whole on screen at 360 x 640 in French with a tall card and the floor's
// coins (they were cut in half there), and on a tall phone too.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart'
    show TowerRewardKind;
import 'package:narrative_data_app/providers/palette_provider.dart';
import 'package:narrative_data_app/screens/tower/tower_spoils_view.dart';
import 'package:narrative_data_app/theme/stitched_ink.dart';

import 'support/fonts.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();
  for (final size in const [Size(360, 640), Size(360, 780), Size(412, 892)]) {
    testWidgets('${size.width.toInt()} x ${size.height.toInt()} (fr)', (
      tester,
    ) async {
      await tester.runAsync(loadAppFonts);
      SharedPreferences.setMockInitialValues({'app_language': 'fr'});
      usePhone(tester, size);
      // The phone's bars: the app is drawn between them.
      const bars = FakeViewPadding(top: 24, bottom: 48);
      tester.view.padding = bars;
      tester.view.viewPadding = bars;
      final run = towerStart(
        seed: 5,
        raceId: 'human',
        professionId: 'mage',
        data: data,
      ).copyWith(floor: 4);
      var confirmed = 0;
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: buildAppTheme(
              AppPalette.stitchedInk.schemeFor(Brightness.dark),
            ),
            home: Scaffold(
              appBar: AppBar(title: const Text('La Tour de Cendre')),
              // As on the floor page, the body stands inside the bars.
              body: SafeArea(
                child: TowerPickConfirm(
                  run: run,
                  data: data,
                  reward: const TowerReward(
                    TowerRewardKind.die,
                    id: 'lantern_die',
                  ),
                  loot: true,
                  styled: true,
                  coinsGained: 3,
                  onConfirm: () => confirmed++,
                  onChange: () {},
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      for (final k in ['tower_change', 'tower_confirm']) {
        final r = tester.getRect(find.byKey(Key(k)));
        expect(
          r.bottom,
          lessThanOrEqualTo(size.height - bars.bottom),
          reason: '$k at $r on a $size screen, under the navigation bar',
        );
      }
      await tester.tap(find.byKey(const Key('tower_confirm')));
      expect(confirmed, 1);
    });
  }
}
