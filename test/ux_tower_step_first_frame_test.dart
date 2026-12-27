// A step of the floor never shows a frame without its card: the gear question
// (a sheet over the snow) is on the very first frame after the pouch's Take
// (QA's v2.10.113 numbers: 36 of 52 Takes showed the rail and tabs only for
// 50 to 100 ms).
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

import 'package:narrative_data_app/data/tower/tower_hero.dart';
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
import 'support/tower_worn.dart';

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
      for (final t in [150, 300, 600]) {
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
      () => c.read(appLanguageProvider.notifier).setLanguage(AppLanguage.en),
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

  testWidgets('climb', (tester) async {
    final data = towerDataFromAssets();
    final start = towerStart(
      seed: 5,
      raceId: 'human',
      professionId: 'warrior',
      rules: 13,
      data: data,
    );
    final hero = towerHeroOf(start, data);
    // Every slot worn: only then does a piece taken ask (#1944).
    final run = towerAllWorn(
      towerAfterFight(
        start.copyWith(floor: 10),
        data,
        won: true,
        healthLeft: hero.maxHealth,
        potionsLeft: start.potions,
        maxHealthBefore: hero.maxHealth,
      ),
      data,
    );
    await scenario(tester, 'm-climb', run, (move, grab, settle) async {
      await tester.tap(find.byKey(const Key('tower_pouch_0')).first);
      await settle(12);
      await tester.tap(find.byKey(const Key('tower_card_0')).first);
      await settle(8);
      await tester.tap(find.byKey(const Key('tower_take')).first);
      await tester.pump(); // the first frame of the new step
      expect(
        find.byKey(const Key('tower_gear_replace')),
        findsOneWidget,
        reason: 'the gear question is on the first frame',
      );
      expect(find.byKey(const Key('tower_gear_replace_yes')), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 100));
      // The overlay took over: still one sheet, not two.
      expect(find.byKey(const Key('tower_gear_replace')), findsOneWidget);
      expect(find.byKey(const Key('tower_gear_replace_yes')), findsOneWidget);
    });
  });
}
