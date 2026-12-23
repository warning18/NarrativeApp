// The merge moment (towerShowFuseMoment): two real cards come together, a
// ring pulses, the new card stands under FUSION; reduced motion shows only
// that last frame. Pictures with UX_SHOTS=<folder>.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_run.dart';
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

  testWidgets('the merge shows both cards, then the new one under FUSION',
      (tester) async {
    await tester.runAsync(loadAppFonts);
    mockTts();
    SharedPreferences.setMockInitialValues(
        {'app_language': 'fr', 'tutorial_enabled': false});
    usePhone(tester, const Size(360, 740));
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await container
        .read(appLanguageProvider.notifier)
        .setLanguage(AppLanguage.fr);
    final run = towerStart(
        seed: 5,
        raceId: 'human',
        professionId: 'warrior',
        rules: 7,
        data: data);
    final recipe = (data.merges.keys.toList()..sort()).first;
    final key = GlobalKey();
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: RepaintBoundary(
        key: key,
        child: MaterialApp(
          theme: buildAppTheme(
              container.read(appPaletteProvider).schemeFor(Brightness.light)),
          home: Scaffold(
            body: Consumer(
              builder: (context, ref, _) => Center(
                child: TextButton(
                    key: const Key('go'),
                    onPressed: () =>
                        towerShowFuseMoment(context, ref, run, data, recipe),
                    child: const Text('go')),
              ),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.byKey(const Key('go')));
    await tester.pump();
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
}
