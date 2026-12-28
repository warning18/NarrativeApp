// QA, 540: on a 360 x 640 phone a guardian's arrival (its name, the weather,
// the storm) hid the storm's row under the panel's foot with no sign that it
// scrolled. On a short screen with three rows the picture gives way and every
// row stands in sight; a tall phone keeps the picture.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_floor_effects.dart';
import 'package:narrative_data_app/screens/tower/tower_arrival.dart';

import 'support/fonts.dart';
import 'support/pump.dart';

const _rows = [
  TowerFloorEffect(
      kind: TowerFloorEffectKind.boss,
      nameKey: 'descent_floor_boss',
      lineKey: 'descent_boss_line_12',
      red: true,
      args: {'n': '12'}),
  TowerFloorEffect(
      kind: TowerFloorEffectKind.weather,
      nameKey: 'weather_rain',
      lineKey: 'weather_rain_effect',
      red: false),
  TowerFloorEffect(
      kind: TowerFloorEffectKind.storm,
      nameKey: 'anomaly_thunderstorm',
      lineKey: 'anomaly_omen_storm',
      red: true,
      args: {'name': 'anomaly_thunderstorm'}),
];

void main() {
  setUp(() => towerArrivalWeatherStays = true);
  tearDown(() => towerArrivalWeatherStays = false);

  for (final (size, picture) in const [
    (Size(360, 640), false),
    (Size(384, 832), true),
  ]) {
    testWidgets(
        '${size.width.toInt()}x${size.height.toInt()}: every row in sight',
        (tester) async {
      await tester.runAsync(loadAppFonts);
      SharedPreferences.setMockInitialValues({'app_language': 'en'});
      usePhone(tester, size);
      await tester.pumpWidget(ProviderScope(
          child: MaterialApp(
              home: Scaffold(
                  body: TowerArrival(
                      floor: 12, effects: _rows, onClose: () {})))));
      // The rain streaks over the picture never settle.
      await settleRounds(tester, rounds: 12, realMs: 20);
      expect(find.byKey(const Key('tower_arrival_vignette')),
          picture ? findsOneWidget : findsNothing);
      final panel =
          tester.getRect(find.byKey(const Key('tower_arrival_panel')));
      for (var i = 0; i < _rows.length; i++) {
        final row = tester.getRect(find.byKey(Key('tower_arrival_row_$i')));
        expect(row.bottom, lessThanOrEqualTo(panel.bottom + 0.5),
            reason: 'row $i under the panel foot');
      }
    });
  }
}
