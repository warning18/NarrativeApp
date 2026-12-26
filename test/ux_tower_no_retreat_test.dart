// Back in a Tower fight (once begun) says so: "No retreat in the Tower", in
// English and French. Pictures with UX_SHOTS=<folder>.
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

import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/main.dart';
import 'package:narrative_data_app/providers/fight_random_provider.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';

import 'support/fight_page_driver.dart';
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

  Future<void> scenario(
      WidgetTester tester,
      String tag,
      TowerRun run,
      Future<void> Function(
              Future<void> Function(String, Finder) move,
              Future<void> Function(String) grab,
              Future<void> Function([int]) settle)
          go) async {
    await tester.runAsync(loadAppFonts);
    mockTts();
    WidgetsApp.debugAllowBannerOverride = false;
    SharedPreferences.setMockInitialValues({
      towerRunPrefsKey: jsonEncode(run.toJson()),
      'tutorial_enabled': false,
    });
    final key = GlobalKey();
    usePhone(tester, const Size(360, 780));
    await tester.pumpWidget(RepaintBoundary(
        key: key,
        child: ProviderScope(
            overrides: [fightRandomProvider.overrideWithValue(() => Random(1))],
            child: const MyApp())));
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
      for (final t in [150, 300, 600]) {
        await tester.pump(Duration(milliseconds: t - at));
        at = t;
        await grab('$name-$t');
      }
      await settle(14);
    }

    await settle(12);
    final c =
        ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));
    await tester.runAsync(
        () => c.read(appLanguageProvider.notifier).setLanguage(AppLanguage.en));
    await settle(4);
    await tester.tap(find.byKey(const Key('menu_tower')));
    await settle(10);
    await tester.tap(find.byKey(const Key('tower_continue')));
    await settle(20);
    await grab('$tag-floor');
    await go(move, grab, settle);
    expect(tester.takeException(), isNull);
  }

  testWidgets('Back in a Tower fight says there is no retreat', (tester) async {
    final data = towerDataFromAssets();
    final start = towerStart(
        seed: 5,
        raceId: 'human',
        professionId: 'warrior',
        rules: 13,
        data: data);
    final run = start;
    await scenario(tester, 'r-fight', run, (move, grab, settle) async {
      final fb = find.byKey(const Key('tower_fight'));
      await tester.ensureVisible(fb.first);
      await tester.pump();
      await tester.tap(fb.first);
      await settle(24);
      final eb = find.text('Enter Battle');
      // The page before the fight, while there is one (gone in v2.10.522).
      if (eb.evaluate().isNotEmpty) {
        await tester.ensureVisible(eb.first);
        await tester.pump();
        await tester.tap(eb.first);
      }
      await settle(14);
      expect(
          await FightPageDriver.wait(tester, (page) => page.canRoll), isTrue);
      await FightPageDriver.of(tester).roll();
      await settle(30);
      final c =
          ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));
      for (final (lang, line) in [
        (AppLanguage.en, 'No retreat in the Tower.'),
        (AppLanguage.fr, 'Pas de retraite dans la Tour.'),
      ]) {
        await tester.runAsync(
            () => c.read(appLanguageProvider.notifier).setLanguage(lang));
        await settle(6);
        await tester.binding.handlePopRoute();
        await tester.pump(const Duration(milliseconds: 400));
        expect(find.text(line), findsOneWidget, reason: '$lang: Back says so');
        await tester.pump(const Duration(milliseconds: 100));
        await grab('r-no-retreat-${lang.name}-360');
        await tester.tapAt(const Offset(180, 700));
        await tester.pump(const Duration(seconds: 3));
        await settle(8);
      }
    });
  });
}
