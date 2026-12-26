// The tower behind the end of a climb (the user's decision of 26 December
// 2026): the floors won burn, the floor of the fall is red, the best climb
// stays as embers; a screen reader hears the best floor.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_recap.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/screens/tower/tower_end_screen.dart';
import 'package:narrative_data_app/widgets/tower_lights.dart';

import 'support/bundle.dart';
import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

void main() {
  freshBundlePerTest();
  final data = towerDataFromAssets();

  for (final size in const [Size(384, 832), Size(360, 640)]) {
    testWidgets(
        'a death on floor 9 at ${size.width.toInt()}x${size.height.toInt()}: '
        'eight fires, the ninth red, embers to the best floor', (tester) async {
      await tester.runAsync(loadAppFonts);
      mockTts();
      SharedPreferences.setMockInitialValues({'tutorial_enabled': false});
      usePhone(tester, size);
      final run = towerStart(
              seed: 3, raceId: 'human', professionId: 'warrior', data: data)
          .copyWith(
              floor: 9,
              status: TowerStatus.dead,
              killer: const TowerKiller(
                  floor: 9,
                  foeId: 'slum_thug',
                  round: 4,
                  cause: TowerDeathCause.attrition));
      await tester.pumpWidget(ProviderScope(
          child: MaterialApp(
              home: TowerEndScreen(
                  run: run,
                  progress: const TowerProgress(marks: 140, bestFloor: 12)))));
      await settleRounds(tester, rounds: 14, realMs: 20);
      expect(tester.takeException(), isNull);
      final lights = tester.widget<TowerLights>(find.byType(TowerLights).first);
      expect(lights.won, 8);
      expect(lights.fell, 9);
      expect(lights.best, 12);
      expect(lights.descent, isFalse);
      expect(tester.getSemantics(find.byKey(const Key('tower_lights'))).label,
          'Best floor 12');
      // The page's own words stay.
      expect(find.byKey(const Key('tower_end_floor')), findsOneWidget);
    });
  }
}
