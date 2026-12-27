// The next foe's banner shows on the bonfire scene only (the user's note 22 of
// 9 December: "Pantheon should not have the banner next fight"): never over
// the pouches (the pantheon's clans, the gear and the supplies), whatever the
// floor is. Pictures with UX_SHOTS=<folder>.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_pouch.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/providers/palette_provider.dart';
import 'package:narrative_data_app/screens/tower/tower_bonfire.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';
import 'package:narrative_data_app/theme/stitched_ink.dart';

import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

void main() {
  final shots = Platform.environment['UX_SHOTS'];
  final data = towerDataFromAssets();
  setUp(() {
    towerPouchOverride = true;
    towerBonfireOn = true;
  });
  tearDown(() {
    towerPouchOverride = null;
    towerBonfireOn = false;
  });

  testWidgets('no banner over the pouch step', (tester) async {
    await tester.runAsync(loadAppFonts);
    mockTts();
    final start = towerStart(
      seed: 5,
      raceId: 'human',
      professionId: 'warrior',
      rules: 7,
      data: data,
    );
    final run = towerAfterFight(
      start.copyWith(floor: 3),
      data,
      won: true,
      healthLeft: start.health,
    );
    expect(run.atPouchStep, isTrue);
    SharedPreferences.setMockInitialValues({
      'app_language': 'en',
      'tower_run_v1': jsonEncode(run.toJson()),
      'tutorial_enabled': false,
    });
    usePhone(tester, const Size(412, 860));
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
            theme: buildAppTheme(
              container.read(appPaletteProvider).schemeFor(Brightness.light),
            ),
            home: const TowerFloorScreen(),
          ),
        ),
      ),
    );
    await settleRounds(tester, rounds: 30, realMs: 20);
    expect(find.byKey(const Key('tower_pouch_step')), findsOneWidget);
    if (shots != null) {
      Directory(shots).createSync(recursive: true);
      await tester.runAsync(() async {
        final b =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await b.toImage(pixelRatio: 2);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        File('$shots/pouch-step.png')
            .writeAsBytesSync(bytes!.buffer.asUint8List());
      });
    }
    expect(
      find.byKey(const Key('tower_foe_banner')),
      findsNothing,
      reason: 'the banner is the bonfire scene\'s alone',
    );
    await tester.pumpWidget(const SizedBox());
  });
}
