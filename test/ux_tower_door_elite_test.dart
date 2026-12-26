// The door step warns of an Elite on the landing (v2.10.161, Core's
// TowerDoorView.landingElite / landingElitePack): one red line above the
// doors, "Past the door: an Elite." / "Past the door: an Elite pack.",
// none on a plain landing. 360 px, English and French. Pictures with
// UX_SHOTS=<folder>.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_doors.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/providers/palette_provider.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';
import 'package:narrative_data_app/theme/stitched_ink.dart';

import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

void main() {
  final shots = Platform.environment['UX_SHOTS'];
  final data = towerDataFromAssets();
  setUp(() => towerDoorsOverride = true);
  tearDown(() => towerDoorsOverride = null);

  TowerRun landing(int seed, int floor) => towerDealDoors(towerStart(
          seed: seed,
          raceId: 'human',
          professionId: 'warrior',
          rules: 12,
          data: data)
      .copyWith(floor: floor, doors: [], status: TowerStatus.climbing));

  testWidgets('the Elite warning above the doors', (tester) async {
    await tester.runAsync(loadAppFonts);
    // The first landing found with an Elite, an Elite pack, and neither.
    TowerRun? elite, pack, plain;
    for (var s = 1; s < 300; s++) {
      for (final f in towerForkFloors) {
        final r = landing(s, f + 1);
        final v = towerDoorViewOf(r, data);
        if (v == null) continue;
        if (v.landingElitePack) {
          pack ??= r;
        } else if (v.landingElite) {
          elite ??= r;
        } else {
          plain ??= r;
        }
      }
    }

    mockTts();
    final cases = <(String, TowerRun?, AppLanguage)>[
      ('elite', elite, AppLanguage.en),
      ('elite', elite, AppLanguage.fr),
      // An Elite pack is rare in the seeds scanned: checked when one is found.
      if (pack != null) ('pack', pack, AppLanguage.en),
      ('plain', plain, AppLanguage.en),
    ];
    for (final (name, run, lang) in cases) {
      expect(run, isNotNull, reason: 'a $name landing exists in the seeds');
      SharedPreferences.setMockInitialValues({
        'app_language': lang.name,
        'tower_run_v1': jsonEncode(run!.toJson()),
        'tutorial_enabled': false,
      });
      usePhone(tester, const Size(360, 780));
      final container = ProviderContainer();
      addTearDown(container.dispose);
      await container.read(appLanguageProvider.notifier).setLanguage(lang);
      final key = GlobalKey();
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: RepaintBoundary(
          key: key,
          child: MaterialApp(
              theme: buildAppTheme(container
                  .read(appPaletteProvider)
                  .schemeFor(Brightness.light)),
              home: const TowerFloorScreen()),
        ),
      ));
      await settleRounds(tester, rounds: 25, realMs: 20);
      final line = find.byKey(const Key('tower_door_landing_elite'));
      if (name == 'plain') {
        expect(line, findsNothing);
      } else {
        expect(line, findsOneWidget, reason: '$name ${lang.name}');
        final text = tester.widget<Text>(line).data!;
        // What follows the doors, not a floor number (it read like the
        // Elite door; round 2).
        expect(
            text.startsWith('Past the door') ||
                text.startsWith('Après la porte'),
            isTrue,
            reason: text);
        expect(text.contains('pack') || text.contains('meute'), name == 'pack');
      }
      if (shots != null) {
        Directory(shots).createSync(recursive: true);
        await tester.runAsync(() async {
          final b =
              key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          final image = await b.toImage(pixelRatio: 2);
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          File('$shots/door-elite-$name-${lang.name}.png')
              .writeAsBytesSync(bytes!.buffer.asUint8List());
        });
      }
    }
  });
}
