// The Tower fight's targeting (the user's pick, 2 Dec 2026): a die aimed at a
// FIGURE, not a bar. A picked die marks the figure it strikes (gold brackets,
// a chevron, a glow), its blow is ghosted on that foe's bar the way a blow on
// the hero is ghosted on the hero's, the passive marks stand on the panels
// (the hero's odds, an eye per foe), and a die can be dragged onto another
// foe's figure. PICTURES (UX_SHOTS=<folder>) at 412 and 360.
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/settings_fold.dart';

import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_doors.dart'
    show towerDoorsOverride;
import 'package:narrative_data_app/combat/armour_meter.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/l10n/app_strings.dart' show trFor;
import 'package:narrative_data_app/main.dart';
import 'package:narrative_data_app/providers/fight_random_provider.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_kit.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';

import 'package:narrative_data_app/screens/settings_screen.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_armour_chip.dart';
import 'package:narrative_data_app/screens/tower/tower_armour_try.dart';

import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';
import 'support/todays_fight_page.dart';

void main() {
  pinTodaysFightPage();
  final shots = Platform.environment['UX_SHOTS'];
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
  });
  tearDown(() {
    towerPanelLayout.value = null;
    towerDoorsOverride = null;
  });

  // One test for every case (a second one in a file leaks state).
  testWidgets(
    'the armour chip under the hero\'s bar: the flat armour, then the meter',
    (tester) async {
      await tester.runAsync(loadAppFonts);
      mockTts();
      WidgetsApp.debugAllowBannerOverride = false;
      // Floor 23 is a fork landing: the door step would come before the fight.
      towerDoorsOverride = false;
      final data = towerDataFromAssets();
      final key = GlobalKey();

      Future<void> boot(
        int seed,
        int floor,
        Size size, {
        AppLanguage lang = AppLanguage.en,
      }) async {
        var run = towerStart(
          seed: seed,
          raceId: 'human',
          professionId: 'warrior',
          data: data,
        );
        if (floor > 1) run = run.copyWith(floor: floor);
        SharedPreferences.setMockInitialValues({
          towerRunPrefsKey: jsonEncode(run.toJson()),
          'tutorial_enabled': false,
        });
        usePhone(tester, size);
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(
          RepaintBoundary(
            key: key,
            child: ProviderScope(
              overrides: [
                fightRandomProvider.overrideWithValue(() => Random(1)),
              ],
              child: const MyApp(),
            ),
          ),
        );
        Future<void> settle([int n = 8]) =>
            settleRounds(tester, rounds: n, realMs: 40);
        Future<void> tapKey(String k) async {
          final f = find.byKey(Key(k));
          await tester.ensureVisible(f.first);
          await tester.pump();
          await tester.tap(f.first);
          await settle(10);
        }

        await settle(12);
        final c = ProviderScope.containerOf(
          tester.element(find.byType(MaterialApp)),
        );
        await tester.runAsync(
          () => c.read(appLanguageProvider.notifier).setLanguage(lang),
        );
        await settle(4);
        await tapKey('menu_tower');
        await tapKey('tower_continue');
        await tapKey('tower_fight');
        await settle(12);
        // The foes' throw (and, in an ambush, their blows) comes first: Roll is
        // off until it is over (v2.10.191), so it is tapped as soon as it works.
        final roll = find.text(trFor(lang, 'roll_dice_button'));
        final rolled = find.text(trFor(lang, 'confirm_roll_button'));
        for (var i = 0; i < 60 && rolled.evaluate().isEmpty; i++) {
          if (roll.evaluate().isNotEmpty) {
            await tester.tap(roll.first, warnIfMissed: false);
          }
          await settle(6);
        }
        await settle(4);
      }

      Future<void> shot(String name) async {
        if (shots == null) return;
        Directory(shots).createSync(recursive: true);
        await tester.runAsync(() async {
          final render =
              key.currentContext!.findRenderObject() as RenderRepaintBoundary;
          final image = await render.toImage(pixelRatio: 2);
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          File('$shots/$name.png')
              .writeAsBytesSync(bytes!.buffer.asUint8List());
        });
      }

      towerPanelLayout.value = TowerPanelLayout.ordinary;
      // The meter off: the chip says the flat armour (a number under the bar).
      await boot(5, 5, const Size(412, 915));
      final chip = find.byKey(const Key('armour_chip_player'));
      expect(chip, findsOneWidget);
      expect(
        find.descendant(of: chip, matching: find.byIcon(Icons.shield_outlined)),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: chip,
          matching: find.textContaining(RegExp(r'^\d+$')),
        ),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('foe_guard_chip')),
        findsNothing,
        reason: 'a foe with no guard up shows no chip',
      );
      await shot('armour-flat-412');
      // The meter on (a new climb reads the switch): the chip is the meter.
      armourMeterOverride = true;
      addTearDown(() => armourMeterOverride = null);
      await boot(5, 5, const Size(412, 915));
      expect(find.byKey(const Key('armour_chip_player')), findsOneWidget);
      await shot('armour-meter-412');
      // 320 FR.
      await boot(3, 23, const Size(320, 640), lang: AppLanguage.fr);
      expect(find.byKey(const Key('armour_chip_player')), findsOneWidget);
      await shot('armour-meter-fr-320');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('the chip drains: the number, then the preview', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              InkArmourChip(key: Key('a'), value: 24),
              InkArmourChip(key: Key('b'), value: 24, after: 12),
              InkArmourChip(key: Key('c'), value: 24, after: 24),
            ],
          ),
        ),
      ),
    );
    expect(find.text('24'), findsNWidgets(2));
    expect(find.text('24 » 12'), findsOneWidget);
    expect(find.byIcon(Icons.shield_outlined), findsNWidgets(3));
  });

  testWidgets('the Settings row turns the armour meter on', (tester) async {
    SharedPreferences.setMockInitialValues({});
    usePhone(tester, const Size(412, 860));
    final container = ProviderContainer();
    addTearDown(container.dispose);
    addTearDown(() => armourMeterOverride = null);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: SettingsScreen()),
      ),
    );
    await tester.pump();
    final row = find.byKey(const Key('armour_meter_setting'));
    await openSettingsFoldFor(tester, row);
    await tester.scrollUntilVisible(
      row,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(container.read(armourTryProvider), isFalse);
    await tester.tap(find.descendant(of: row, matching: find.byType(Switch)));
    await tester.pump();
    expect(container.read(armourTryProvider), isTrue);
    expect(armourMeterOverride, isTrue);
    await tester.tap(find.descendant(of: row, matching: find.byType(Switch)));
    await tester.pump();
    expect(
      armourMeterOverride,
      isNull,
      reason: 'off puts the game\'s switch back',
    );
  });
}
