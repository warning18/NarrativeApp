// The door taken leads into its step (M3): at no moment is the floor empty;
// the door taken is still there while the step has arrived, then it is gone
// within the 400 ms budget; with the setting Off it is a cut.
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_doors.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/main.dart';
import 'package:narrative_data_app/providers/fight_random_provider.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';

import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

void main() {
  final shots = Platform.environment['UX_SHOTS'];
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
  });

  tearDown(() => towerDoorsOverride = null);

  Future<void> scenario(
    WidgetTester tester,
    String tag,
    TowerRun run,
    Future<void> Function(
      Future<void> Function(String, Finder) move,
      Future<void> Function(String) grab,
      Future<void> Function([int]) settle,
    )
    go,
  ) async {
    await tester.runAsync(loadAppFonts);
    mockTts();
    WidgetsApp.debugAllowBannerOverride = false;
    SharedPreferences.setMockInitialValues({
      towerRunPrefsKey: jsonEncode(run.toJson()),
      'tutorial_enabled': false,
    });
    final key = GlobalKey();
    usePhone(tester, const Size(360, 780));
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: ProviderScope(
          overrides: [fightRandomProvider.overrideWithValue(() => Random(1))],
          child: const MyApp(),
        ),
      ),
    );
    Future<void> settle([int n = 8]) =>
        settleRounds(tester, rounds: n, realMs: 40);
    Future<void> grab(String name) async {
      if (shots == null) return;
      Directory(shots).createSync(recursive: true);
      await tester.runAsync(() async {
        final render =
            key.currentContext!.findRenderObject() as RenderRepaintBoundary;
        final image = await render.toImage(pixelRatio: 1);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        File('$shots/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
      });
    }

    Future<void> move(String name, Finder f) async {
      await tester.ensureVisible(f.first);
      await tester.pump();
      await tester.tap(f.first);
      await tester.pump();
      await grab('$name-0');
      var at = 0;
      for (final t in [100, 200, 400]) {
        await tester.pump(Duration(milliseconds: t - at));
        at = t;
        await grab('$name-$t');
      }
      await settle(14);
    }

    await settle(12);
    final c = ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    );
    await tester.runAsync(
      () => c
          .read(appLanguageProvider.notifier)
          .setLanguage(
            AppLanguage.values.byName(
              const String.fromEnvironment('LANG', defaultValue: 'en'),
            ),
          ),
    );
    await settle(4);
    await tester.tap(find.byKey(const Key('menu_tower')));
    await settle(10);
    await tester.tap(find.byKey(const Key('tower_continue')));
    await settle(20);
    await grab('$tag-floor');
    await go(move, grab, settle);
    expect(tester.takeException(), isNull);
  }

  testWidgets(
    'the door taken leads, the others fade, the step arrives under it',
    (tester) async {
      towerDoorsOverride = true;
      final data = towerDataFromAssets();
      final start = towerStart(
        seed: 5,
        raceId: 'human',
        professionId: 'warrior',
        rules: 12,
        data: data,
      );
      final run = towerDealDoors(
        start.copyWith(
          floor: 4,
          doors: const [],
          health: 15,
          status: TowerStatus.climbing,
        ),
      );
      await scenario(tester, 'g-doors', run, (move, grab, settle) async {
        // F2: a Rest door says where it brings the health; the band shows it.
        expect(find.byKey(const Key('tower_door_fills_rest')), findsOneWidget);
        expect(find.textContaining('15 /'), findsWidgets);
        await tester.tap(find.byKey(const Key('tower_door_1')));
        await settle(6);
        // The strips make the cards taller: bring the button into view.
        await tester.ensureVisible(find.byKey(const Key('tower_door_take')));
        await tester.tap(find.byKey(const Key('tower_door_take')));
        await tester.pump(); // the first frame of the move
        await tester.pump(const Duration(milliseconds: 100));
        // The door taken is still on screen and the step is already there.
        expect(
          find.byKey(const Key('tower_door_1')),
          findsOneWidget,
          reason: 'the door taken leads',
        );
        expect(
          find.byKey(const Key('tower_fight')),
          findsOneWidget,
          reason: 'the step is there under it: no empty frame',
        );
        await tester.pump(const Duration(milliseconds: 300));
        expect(
          find.byKey(const Key('tower_door_1')),
          findsNothing,
          reason: 'gone within the 400 ms budget',
        );
        expect(find.byKey(const Key('tower_fight')), findsOneWidget);
      });
    },
  );
}
