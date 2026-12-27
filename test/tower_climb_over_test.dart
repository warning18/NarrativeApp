// Climb on the start screen with a climb saved (the flow note's B2,
// docs/proposals/tower-transitions-flow.md): asked first, never overwritten
// unseen. No keeps the climb; yes ends it (abandoned, its marks banked)
// before the new one is chosen. English and French at 360 px; pictures
// with UX_SHOTS=<folder>.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_descent.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/l10n/app_strings.dart';
import 'package:narrative_data_app/providers/palette_provider.dart';
import 'package:narrative_data_app/screens/race_profession_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_providers.dart';
import 'package:narrative_data_app/screens/tower/tower_start_screen.dart';
import 'package:narrative_data_app/theme/stitched_ink.dart';

import 'support/fonts.dart';
import 'support/pump.dart';
import 'support/mocks.dart';
import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();
  final saved = towerStart(
    seed: 5,
    raceId: 'human',
    professionId: 'warrior',
    data: data,
  ).copyWith(floor: 6);

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 20; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('Climb with a climb saved asks first: no keeps it, yes ends it', (
    tester,
  ) async {
    await tester.runAsync(loadAppFonts);
    mockTts();
    final shots = Platform.environment['UX_SHOTS'];
    for (final lang in [AppLanguage.en, AppLanguage.fr]) {
      SharedPreferences.setMockInitialValues({
        'app_language': lang.name,
        towerRunPrefsKey: jsonEncode(saved.toJson()),
        'tutorial_enabled': false,
      });
      usePhone(tester, const Size(360, 780));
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
              key: UniqueKey(),
              theme: buildAppTheme(
                container.read(appPaletteProvider).schemeFor(Brightness.light),
              ),
              home: const TowerStartScreen(),
            ),
          ),
        ),
      );
      await settle(tester);
      expect(container.read(towerProvider).value!.run!.floor, 6);

      // Climb: the question, the floor named.
      await tester.tap(find.byKey(const Key('tower_climb')));
      await settle(tester);
      final body = trFor(
        lang,
        'tower_climb_over_confirm',
      ).replaceAll('{n}', '6');
      expect(find.text(body), findsOneWidget, reason: lang.name);
      expect(
        find.text(trFor(lang, 'tower_climb_over_title')),
        findsOneWidget,
        reason: lang.name,
      );
      expect(find.byKey(const Key('tower_climb_over_yes')), findsOneWidget);
      expect(tester.takeException(), isNull, reason: lang.name);
      if (shots != null) {
        Directory(shots).createSync(recursive: true);
        await tester.runAsync(() async {
          final b =
              key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          final image = await b.toImage(pixelRatio: 2);
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          File('$shots/tower-climb-over-${lang.name}-360.png')
              .writeAsBytesSync(bytes!.buffer.asUint8List());
        });
      }

      // No: the climb is kept, nothing chosen.
      await tester.tap(find.text(trFor(lang, 'cancel')));
      await settle(tester);
      expect(find.byType(RaceProfessionScreen), findsNothing);
      expect(
        container.read(towerProvider).value!.run!.toJson(),
        saved.toJson(),
      );

      // Yes: the climb ends (abandoned, banked), then the new one is chosen.
      await tester.tap(find.byKey(const Key('tower_climb')));
      await settle(tester);
      await tester.tap(find.byKey(const Key('tower_climb_over_yes')));
      await settle(tester);
      final state = container.read(towerProvider).value!;
      expect(state.run, isNull);
      expect(
        state.progress.toJson(),
        const TowerProgress().afterRun(towerAbandon(saved)).toJson(),
      );
      expect(find.byType(RaceProfessionScreen), findsOneWidget);
    }
  });

  testWidgets('a descent saved: the question says its depth, not a floor', (
    tester,
  ) async {
    mockTts();
    final down = descentStart(
      seed: 5,
      raceId: 'human',
      professionId: 'warrior',
      data: data,
    ).copyWith(floor: 6);
    expect(down.isDescent, isTrue);
    SharedPreferences.setMockInitialValues({
      'app_language': 'en',
      towerRunPrefsKey: jsonEncode(down.toJson()),
      'tutorial_enabled': false,
    });
    usePhone(tester, const Size(320, 640));
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: TowerStartScreen())),
    );
    await settle(tester);
    await tester.tap(find.byKey(const Key('tower_climb')));
    await settle(tester);
    expect(
      find.text(
        'A descent is under way at depth 6. Leave it and start a '
        'new one? It ends and earns its marks.',
      ),
      findsOneWidget,
    );
    // A Tower's climb is what is begun here.
    expect(find.text('A new climb?'), findsOneWidget);
    expect(find.textContaining('on floor'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Climb with no climb saved asks nothing', (tester) async {
    mockTts();
    SharedPreferences.setMockInitialValues({'tutorial_enabled': false});
    usePhone(tester, const Size(360, 780));
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: TowerStartScreen())),
    );
    await settle(tester);
    await tester.tap(find.byKey(const Key('tower_climb')));
    await settle(tester);
    expect(find.byKey(const Key('tower_climb_over_yes')), findsNothing);
    expect(find.byType(RaceProfessionScreen), findsOneWidget);
  });
}
