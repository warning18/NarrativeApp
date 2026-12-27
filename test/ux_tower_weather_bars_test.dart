// The Tower's weather stops at the phone's bars (2.10.523, the manager's
// board: under Fog the wisp drew pale rings on the black bands above and
// below the scene). Under every sky, neither the wisp nor the floor's weather
// layer reaches into the status bar or the navigation bar.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/climate.dart' show WeatherKind;
import 'package:narrative_data_app/data/tower/tower_weather.dart' show TowerSky;
import 'package:narrative_data_app/screens/tower/ink/ink_mist.dart'
    show InkMist;
import 'package:narrative_data_app/screens/tower/tower_look.dart';
import 'package:narrative_data_app/screens/tower/tower_sky.dart'
    show towerSkyOverride;
import 'package:narrative_data_app/screens/tower/tower_sky_overlay.dart'
    show TowerSkyOverlay;

void main() {
  tearDown(() => towerSkyOverride = null);
  const size = Size(384, 832);
  const bars = EdgeInsets.only(top: 41, bottom: 48);

  for (final kind in WeatherKind.values) {
    for (final storm in [false, true]) {
      testWidgets('${kind.name}${storm ? ' storm' : ''}: not in the bars', (
        tester,
      ) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        towerSkyOverride = TowerSky(kind, storm: storm);
        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(
              home: MediaQuery(
                data: MediaQueryData(size: size, padding: bars),
                child: TowerNight(
                  sky: true,
                  drift: false,
                  child: SizedBox.expand(),
                ),
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 100));
        for (final layer in [
          find.byType(InkMist),
          find.byType(TowerSkyOverlay),
        ]) {
          for (final e in layer.evaluate()) {
            final r = tester.getRect(find.byWidget(e.widget));
            expect(
              r.top,
              greaterThanOrEqualTo(bars.top),
              reason: '${e.widget.runtimeType} under the status bar',
            );
            expect(
              r.bottom,
              lessThanOrEqualTo(size.height - bars.bottom),
              reason: '${e.widget.runtimeType} over the navigation bar',
            );
          }
        }
      });
    }
  }
}
