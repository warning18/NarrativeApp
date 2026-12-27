// The tower behind the end of a climb (the user's decision of 26 December
// 2026): the floors won burn, the floor of the fall is red, the best climb
// stays as embers; a screen reader hears the best floor.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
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
      'eight fires, the ninth red, embers to the best floor',
      (tester) async {
        await tester.runAsync(loadAppFonts);
        mockTts();
        SharedPreferences.setMockInitialValues({'tutorial_enabled': false});
        usePhone(tester, size);
        final run =
            towerStart(
              seed: 3,
              raceId: 'human',
              professionId: 'warrior',
              data: data,
            ).copyWith(
              floor: 9,
              status: TowerStatus.dead,
              killer: const TowerKiller(
                floor: 9,
                foeId: 'slum_thug',
                round: 4,
                cause: TowerDeathCause.attrition,
              ),
            );
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              home: TowerEndScreen(
                run: run,
                progress: const TowerProgress(marks: 140, bestFloor: 12),
              ),
            ),
          ),
        );
        await settleRounds(tester, rounds: 14, realMs: 20);
        expect(tester.takeException(), isNull);
        final lights = tester.widget<TowerLights>(
          find.byType(TowerLights).first,
        );
        expect(lights.won, 8);
        expect(lights.fell, 9);
        expect(lights.best, 12);
        expect(lights.descent, isFalse);
        expect(
          tester.getSemantics(find.byKey(const Key('tower_lights'))).label,
          'Best floor 12',
        );
        // The page's own words stay.
        expect(find.byKey(const Key('tower_end_floor')), findsOneWidget);
      },
    );
  }

  testWidgets('no lit window behind the way on: French, 360x640, text 1.3, the '
      'rows above and under the gold line are near black', (tester) async {
    await tester.runAsync(loadAppFonts);
    mockTts();
    SharedPreferences.setMockInitialValues({
      'tutorial_enabled': false,
      'app_language': 'fr',
    });
    usePhone(tester, const Size(360, 640));
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final run =
        towerStart(
          seed: 3,
          raceId: 'human',
          professionId: 'warrior',
          data: data,
        ).copyWith(
          floor: 12,
          status: TowerStatus.dead,
          killer: const TowerKiller(
            floor: 12,
            foeId: 'slum_thug',
            round: 2,
            cause: TowerDeathCause.attrition,
          ),
        );
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          home: TowerEndScreen(
            run: run,
            progress: const TowerProgress(marks: 120, bestFloor: 14),
          ),
        ),
      ),
    );
    await settleRounds(tester, rounds: 14, realMs: 20);
    // The shade starts above the first button and reaches the page's foot.
    final shade = tester.getRect(find.byKey(const Key('tower_end_foot_shade')));
    final first = tester.getRect(find.byKey(const Key('tower_end_again_same')));
    final back = tester.getRect(find.byKey(const Key('tower_end_back')));
    expect(shade.top, lessThanOrEqualTo(first.top));
    expect(shade.bottom, greaterThanOrEqualTo(back.bottom));
    expect(towerEndFootShade, greaterThanOrEqualTo(0.9));

    // What is painted: the strips just above and just under the gold
    // line's words, across the page, hold no bright pixel (a lit window
    // would; a snowflake is one or two pixels, so a few are let through).
    final words = tester.getRect(
      find.descendant(
        of: find.byKey(const Key('tower_end_back')),
        matching: find.byType(RichText),
      ),
    );
    final out = Platform.environment['SHOTS'];
    final bright = await tester.runAsync(() async {
      final layer = tester.binding.renderViews.first.debugLayer! as OffsetLayer;
      final image = await layer.toImage(
        Offset.zero & tester.binding.renderViews.first.size,
      );
      if (out != null) {
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        File(out).writeAsBytesSync(png!.buffer.asUint8List());
      }
      final bytes = (await image.toByteData())!;
      var count = 0, seen = 0;
      void strip(double from, double to) {
        for (var y = from.round(); y < to.round(); y++) {
          for (var x = 0; x < image.width; x++) {
            final i = (y * image.width + x) * 4;
            final luma =
                bytes.getUint8(i) * 0.5 +
                bytes.getUint8(i + 1) * 0.4 +
                bytes.getUint8(i + 2) * 0.1;
            seen++;
            if (luma > 70) count++;
          }
        }
      }

      strip(words.top - 8, words.top - 1);
      strip(words.bottom + 1, words.bottom + 8);
      return count / seen;
    });
    expect(
      bright,
      lessThan(0.01),
      reason:
          'bright pixels around the gold line: lit windows show '
          'behind it',
    );
  });
}
