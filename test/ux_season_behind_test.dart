// The season's leaves and petals go behind every card and every button of the
// Tower, never over their words (the user's weather rule, as for the fog): the
// Take button and each card of a hand sit in a box the fall does not draw into
// (InkSeasonBehind). Pictures with UX_SHOTS=<folder> (LEAF_NAME names them).
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/providers/palette_provider.dart';
import 'package:narrative_data_app/screens/level_up_screen.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_weather.dart'
    show InkSeasonBehind;
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';
import 'package:narrative_data_app/theme/stitched_ink.dart';

import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();
  final start = towerStart(
    seed: 5,
    raceId: 'human',
    professionId: 'warrior',
    data: data,
    events: 0,
    rules: 2,
  );
  final run = start.copyWith(
    status: TowerStatus.choosing,
    table: TowerTableKind.levelUp,
    offer: const [
      TowerReward(TowerRewardKind.gear, id: 'sword_t6'),
      TowerReward(TowerRewardKind.die, id: 'vigil_die'),
      TowerReward(TowerRewardKind.spell, id: 'spell_ember_wave'),
    ],
  );
  final shots = Platform.environment['UX_SHOTS'];

  testWidgets('the cards and the Take button hide the season\'s fall', (
    tester,
  ) async {
    final shadows = debugDisableShadows;
    debugDisableShadows = false;
    await tester.runAsync(loadAppFonts);
    mockTts();
    for (final width in [412.0, 360.0]) {
      SharedPreferences.setMockInitialValues({
        'app_language': 'en',
        'tower_run_v1': jsonEncode(run.toJson()),
        'tutorial_enabled': false,
      });
      usePhone(tester, Size(width, 900));
      final container = ProviderContainer();
      addTearDown(container.dispose);
      await container
          .read(appLanguageProvider.notifier)
          .setLanguage(AppLanguage.en);
      final key = GlobalKey();
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: RepaintBoundary(
            key: key,
            child: MaterialApp(
              key: UniqueKey(),
              theme: buildAppTheme(
                container.read(appPaletteProvider).schemeFor(Brightness.light),
              ),
              home: const TowerFloorScreen(),
            ),
          ),
        ),
      );
      Future<void> settle([int n = 30]) =>
          settleRounds(tester, rounds: n, realMs: 20);
      await settle();
      for (
        var i = 0;
        i < 20 && find.byKey(const Key('tower_card_0')).evaluate().isEmpty;
        i++
      ) {
        final level = find.byType(LevelUpScreen);
        if (level.evaluate().isNotEmpty) {
          Navigator.of(tester.element(level)).pop();
        }
        await settle(5);
      }
      await settle(25);
      expect(tester.takeException(), isNull);
      // The button's own box (its background builder) hides it too.
      expect(
        find.descendant(
          of: find.byKey(const Key('tower_take')),
          matching: find.byType(InkSeasonBehind),
        ),
        findsOneWidget,
      );
      for (final key in [
        const Key('tower_styled_0'),
        const Key('tower_styled_1'),
        const Key('tower_styled_2'),
      ]) {
        expect(
          find.ancestor(
            of: find.byKey(key),
            matching: find.byType(InkSeasonBehind),
          ),
          findsWidgets,
          reason: '$key',
        );
      }
      if (shots != null) {
        Directory(shots).createSync(recursive: true);
        await tester.runAsync(() async {
          final b =
              key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          final image = await b.toImage(pixelRatio: 2);
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          File(
            '$shots/leaf-${Platform.environment['LEAF_NAME'] ?? 'now'}-${width.toInt()}.png',
          ).writeAsBytesSync(bytes!.buffer.asUint8List());
        });
      }
    }
    debugDisableShadows = shadows;
  });
}
