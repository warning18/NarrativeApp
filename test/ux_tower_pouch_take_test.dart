// The pouch step as a fanned hand with a Take button (v2.10.280, the user's
// pick): the backs fan out; a tap lifts the pouch (level, a little bigger,
// the others lean away and dim) with its line under it, and Take opens it.
// Off (towerPouchTakeOn false, the older tests), a tap opens at once.
// Pictures with UX_SHOTS=<folder>.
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
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_packet.dart'
    show towerPacketsOn;
import 'package:narrative_data_app/screens/tower/tower_pouch_step.dart'
    show towerPouchTakeOn;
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
    towerPouchTakeOn = true;
  });
  tearDown(() {
    towerPouchOverride = null;
    towerPouchTakeOn = false;
  });

  testWidgets('a tap lifts a pouch; Take opens it', (tester) async {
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
    Future<void> settle([int n = 30]) =>
        settleRounds(tester, rounds: n, realMs: 20);
    Future<void> shot(String file) async {
      if (shots == null) return;
      Directory(shots).createSync(recursive: true);
      await tester.runAsync(() async {
        final b =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await b.toImage(pixelRatio: 2);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        File('$shots/pouch-take-$file.png')
            .writeAsBytesSync(bytes!.buffer.asUint8List());
      });
    }

    await settle();
    expect(find.byKey(const Key('tower_pouch_step')), findsOneWidget);
    FilledButton take() =>
        tester.widget<FilledButton>(find.byKey(const Key('tower_pouch_take')));
    expect(take().onPressed, isNull, reason: 'nothing lifted yet');
    expect(find.byKey(const Key('tower_pouch_line')), findsNothing);
    await shot('1-resting');
    await tester.tap(find.byKey(const Key('tower_pouch_1')));
    await settle();
    // With packets each one's contents stay under it: no separate line.
    expect(
      find.byKey(const Key('tower_pouch_line')),
      towerPacketsOn ? findsNothing : findsOneWidget,
    );
    expect(take().onPressed, isNotNull);
    expect(
      find.byKey(const Key('tower_pouch_step')),
      findsOneWidget,
      reason: 'a tap alone does not open it',
    );
    await shot('2-lifted');
    // Another pouch takes the lift.
    await tester.tap(find.byKey(const Key('tower_pouch_0')));
    await settle();
    // With packets each one's contents stay under it: no separate line.
    expect(
      find.byKey(const Key('tower_pouch_line')),
      towerPacketsOn ? findsNothing : findsOneWidget,
    );
    await shot('3-other');
    await tester.tap(find.byKey(const Key('tower_pouch_take')));
    await settle();
    expect(find.byKey(const Key('tower_pouch_step')), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });
}
