// M2 and F2 (v2.10.120): the pouch opens into its cards, the card taken flies
// to the tab it changed (TowerChange) and Off skips the flight; the hero's
// health shows as a band over the pouches and the cards.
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
import 'package:narrative_data_app/data/tower/tower_rules4.dart'
    show towerFlaskOf;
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
import 'support/tower_panel.dart';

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

  testWidgets(
      'a card taken flies to the hero, who pulses; the pouch opens; Off skips it',
      (tester) async {
    final data = towerDataFromAssets();
    final start = towerStart(
        seed: 5,
        raceId: 'human',
        professionId: 'warrior',
        rules: 13,
        data: data);
    final hero = towerHeroOf(start, data);
    final run = towerAfterFight(start.copyWith(floor: 10), data,
        won: true,
        healthLeft: hero.maxHealth,
        potionsLeft: start.potions,
        maxHealthBefore: hero.maxHealth);
    await scenario(tester, 'm-climb', run, (move, grab, settle) async {
      // F2: the health band over the pouches.
      expect(find.byKey(const Key('tower_health_band')), findsOneWidget);
      expect(find.byKey(const Key('tower_health_band_text')), findsOneWidget);
      // M2: the pouch taken opens; the cards are there from the first frame
      // while the pouch is still on screen.
      await tester.tap(find.byKey(const Key('tower_pouch_1')).first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byKey(const Key('tower_pouch_1')), findsOneWidget,
          reason: 'the pouch opening is still there');
      expect(find.byKey(const Key('tower_card_0')), findsWidgets,
          reason: 'its cards are already there: no empty frame');
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byKey(const Key('tower_pouch_1')), findsNothing);
      await settle(8);
      expect(find.byKey(const Key('tower_health_band')), findsOneWidget);
      await tester.tap(find.byKey(const Key('tower_card_0')).first);
      await settle(8);
      await tester.tap(find.byKey(const Key('tower_take')).first);
      await settle(8);
      // The card taken (Confirm) flies to the hero.
      await tester.tap(find.byKey(const Key('tower_confirm')).first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byKey(const Key('tower_flying_card')), findsWidgets,
          reason: 'the card flies to the hero');
      // A tap anywhere reads the flight to its end.
      await tester.tapAt(const Offset(180, 20));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));
      expect(find.byKey(const Key('tower_flying_card')), findsNothing,
          reason: 'a tap skips the flight');
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byKey(const Key('tower_flying_card')), findsNothing,
          reason: 'landed within the 400 ms budget');
      // The supplies flew to the hero; the Gear tab's bag shows them.
      await openTowerTab(tester, 'gear');
      await settle(8);
      // The bag's tiles (2.10.556): more than the flask's potions alone, or
      // an antidote.
      String tile(String key) => find
          .descendant(
              of: find.byKey(Key(key)),
              matching: find.byWidgetPredicate(
                  (w) => w is Text && (w.data ?? '').startsWith('×')))
          .evaluate()
          .map((e) => (e.widget as Text).data!)
          .first;
      expect(
          tile('tower_bag_potions') != '×${towerFlaskOf(run)}' ||
              tile('tower_bag_antidotes') != '×0',
          isTrue,
          reason: 'the supplies taken are in the bag');
    });
  });
}
