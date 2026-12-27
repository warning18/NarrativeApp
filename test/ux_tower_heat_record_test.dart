// The door's Heat record (UX-2): the best Heat each calling has won, under the
// picker (which still opens its levels account-wide). Pictures with UX_SHOTS.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/providers/palette_provider.dart';
import 'package:narrative_data_app/screens/tower/tower_heat_step.dart';
import 'package:narrative_data_app/theme/stitched_ink.dart';

import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';

void main() {
  final shots = Platform.environment['UX_SHOTS'];

  testWidgets('the record lists the callings that have won, best first', (
    tester,
  ) async {
    await tester.runAsync(loadAppFonts);
    mockTts();
    for (final (lang, size, wonBy) in <(AppLanguage, Size, Map<String, int>)>[
      (
        AppLanguage.en,
        const Size(412, 860),
        {'warrior': 3, 'mage': 1, 'rogue': 0},
      ),
      (
        AppLanguage.fr,
        const Size(360, 780),
        {'warrior': 3, 'mage': 1, 'rogue': 0},
      ),
      (AppLanguage.en, const Size(412, 860), <String, int>{}),
    ]) {
      final progress = TowerProgress(
        heatWon: wonBy.isEmpty ? -1 : 3,
        heatWonBy: wonBy,
        bestFloor: 22,
        runs: 6,
        wins: wonBy.isEmpty ? 0 : 3,
      );
      SharedPreferences.setMockInitialValues({
        'app_language': lang.name,
        'tutorial_enabled': false,
        towerMarksPrefsKey: jsonEncode(progress.toJson()),
      });
      usePhone(tester, size);
      final container = ProviderContainer();
      addTearDown(container.dispose);
      await container.read(appLanguageProvider.notifier).setLanguage(lang);
      final key = GlobalKey();
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: RepaintBoundary(
            key: key,
            child: MaterialApp(
              theme: buildAppTheme(
                container.read(appPaletteProvider).schemeFor(Brightness.light),
              ),
              home: TowerHeatStepScreen(progress: progress),
            ),
          ),
        ),
      );
      await settleRounds(tester, rounds: 30, realMs: 20);
      expect(
        tester.takeException(),
        isNull,
        reason: '${lang.name} ${size.width} ${wonBy.length}',
      );
      if (shots != null) {
        Directory(shots).createSync(recursive: true);
        await tester.runAsync(() async {
          final b =
              key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          final image = await b.toImage(pixelRatio: 2);
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          File(
            '$shots/heat-${lang.name}-${size.width.toInt()}-${wonBy.isEmpty ? 'none' : 'record'}.png',
          ).writeAsBytesSync(bytes!.buffer.asUint8List());
        });
      }
      if (wonBy.isEmpty) {
        expect(find.byKey(const Key('tower_heat_record')), findsNothing);
      } else {
        expect(find.byKey(const Key('tower_heat_record')), findsOneWidget);
        expect(
          find.byKey(const Key('tower_heat_record_warrior')),
          findsOneWidget,
        );
        expect(find.byKey(const Key('tower_heat_record_mage')), findsOneWidget);
        expect(
          find.byKey(const Key('tower_heat_record_rogue')),
          findsOneWidget,
        );
        // The best first.
        final warrior = tester.getTopLeft(
          find.byKey(const Key('tower_heat_record_warrior')),
        );
        final rogue = tester.getTopLeft(
          find.byKey(const Key('tower_heat_record_rogue')),
        );
        expect(warrior.dx < rogue.dx || warrior.dy < rogue.dy, isTrue);
      }
      await tester.pumpWidget(const SizedBox());
    }
  });
}
