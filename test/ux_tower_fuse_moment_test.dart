// The merge moment (towerShowFuseMoment): two real cards come together, a
// ring pulses, the new card stands under FUSION; reduced motion shows only
// that last frame. Pictures with UX_SHOTS=<folder>.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/providers/palette_provider.dart';
import 'package:narrative_data_app/screens/tower/tower_fuse_moment.dart';
import 'package:narrative_data_app/theme/stitched_ink.dart';

import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

void main() {
  final shots = Platform.environment['UX_SHOTS'];
  final data = towerDataFromAssets();

  testWidgets('the merge shows both cards, then the new one under FUSION', (
    tester,
  ) async {
    await tester.runAsync(loadAppFonts);
    mockTts();
    final run0 = towerStart(
      seed: 5,
      raceId: 'human',
      professionId: 'warrior',
      rules: 7,
      data: data,
    );
    final run = run0.copyWith(
      floor: 17,
      status: TowerStatus.choosing,
      table: TowerTableKind.levelUp,
    );
    SharedPreferences.setMockInitialValues({
      'app_language': 'fr',
      'tower_run_v1': jsonEncode(run.toJson()),
      'tutorial_enabled': false,
    });
    usePhone(tester, const Size(360, 740));
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await container
        .read(appLanguageProvider.notifier)
        .setLanguage(AppLanguage.fr);
    final recipe = (data.merges.keys.toList()..sort()).first;
    final key = GlobalKey();
    // The real floor screen underneath, as in the game.
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: RepaintBoundary(
          key: key,
          child: MaterialApp(
            theme: buildAppTheme(
              container.read(appPaletteProvider).schemeFor(Brightness.light),
            ),
            home: Stack(
              children: [
                const TowerFloorScreen(),
                Consumer(
                  builder: (context, ref, _) => Positioned(
                    left: 0,
                    top: 0,
                    child: SizedBox(
                      width: 4,
                      height: 4,
                      child: GestureDetector(
                        key: const Key('go'),
                        onTap: () => towerShowFuseMoment(
                          context,
                          ref,
                          run,
                          data,
                          recipe,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await settleRounds(tester, rounds: 30, realMs: 20);
    await tester.tap(find.byKey(const Key('go')));
    await tester.pump();
    await settleRounds(tester, rounds: 6, realMs: 20);
    expect(find.byKey(const Key('tower_fuse_result')), findsNothing);
    Future<void> shot(String name) async {
      if (shots == null) return;
      Directory(shots).createSync(recursive: true);
      await tester.runAsync(() async {
        final b =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await b.toImage(pixelRatio: 2);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        File('$shots/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
      });
    }

    var ms = 0;
    for (final at in [for (var i = 0; i <= 24; i++) i * 100]) {
      await tester.pump(Duration(milliseconds: at - ms));
      ms = at;
      await shot('fuse-$at');
    }
    expect(find.byKey(const Key('tower_fuse_result')), findsOneWidget);
    expect(find.byKey(const Key('tower_fuse_ribbon')), findsOneWidget);
    expect(find.text('FUSION'), findsOneWidget);
    // It closes by itself after a breath, and the screen is back.
    await tester.pump(const Duration(seconds: 4));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byKey(const Key('tower_fuse_result')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  // A tap a breath before the timer fires starts the fade-out; the timer then
  // finds the dialog still mounted and must not close the floor under it.
  testWidgets('a tap just before the timer leaves the floor screen', (
    tester,
  ) async {
    await tester.runAsync(loadAppFonts);
    mockTts();
    final run =
        towerStart(
          seed: 5,
          raceId: 'human',
          professionId: 'warrior',
          rules: 7,
          data: data,
        ).copyWith(
          floor: 17,
          status: TowerStatus.choosing,
          table: TowerTableKind.levelUp,
        );
    SharedPreferences.setMockInitialValues({
      'app_language': 'fr',
      'tower_run_v1': jsonEncode(run.toJson()),
      'tutorial_enabled': false,
    });
    usePhone(tester, const Size(360, 740));
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await container
        .read(appLanguageProvider.notifier)
        .setLanguage(AppLanguage.fr);
    final recipe = (data.merges.keys.toList()..sort()).first;
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: buildAppTheme(
            container.read(appPaletteProvider).schemeFor(Brightness.light),
          ),
          // The floor is a second route over a first one, as in the game: a
          // wrong pop would leave the first alone.
          home: Builder(
            builder: (rootContext) => Scaffold(
              body: TextButton(
                key: const Key('open_floor'),
                onPressed: () => Navigator.of(rootContext).push(
                  MaterialPageRoute<void>(
                    builder: (_) => Stack(
                      children: [
                        const TowerFloorScreen(),
                        Consumer(
                          builder: (context, ref, _) => Positioned(
                            left: 0,
                            top: 0,
                            child: SizedBox(
                              width: 4,
                              height: 4,
                              child: GestureDetector(
                                key: const Key('go'),
                                onTap: () => towerShowFuseMoment(
                                  context,
                                  ref,
                                  run,
                                  data,
                                  recipe,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('open_floor')));
    await settleRounds(tester, rounds: 30, realMs: 20);
    expect(find.byType(TowerFloorScreen), findsOneWidget);
    await tester.tap(find.byKey(const Key('go')));
    await tester.pump();
    // The animation (1.6 s) and the held breath (1.2 s) end at about 2.8 s:
    // tap at 2.75 s.
    for (var i = 0; i < 55; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.byKey(const Key('tower_fuse_ribbon')), findsOneWidget);
    await tester.tapAt(const Offset(180, 600));
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 20));
    }
    await tester.pump(const Duration(seconds: 1));
    expect(find.byKey(const Key('tower_fuse_ribbon')), findsNothing);
    expect(
      find.byType(TowerFloorScreen),
      findsOneWidget,
      reason: 'the timer did not close the floor screen too',
    );
    expect(tester.takeException(), isNull);
  });
}
