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
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_doors.dart'
    show towerDoorsOverride;
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/l10n/app_strings.dart' show trFor;
import 'package:narrative_data_app/main.dart';
import 'package:narrative_data_app/providers/fight_random_provider.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_kit.dart';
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
  tearDown(() {
    towerPanelLayout.value = null;
    towerDoorsOverride = null;
  });

  // One test for every case (a second one in a file leaks state).
  testWidgets('a lone die kept stays on its board; no strip', (tester) async {
    await tester.runAsync(loadAppFonts);
    mockTts();
    WidgetsApp.debugAllowBannerOverride = false;
    // Floor 23 is a fork landing: the door step would come before the fight.
    towerDoorsOverride = false;
    final data = towerDataFromAssets();
    final key = GlobalKey();

    Future<void> boot(int seed, int floor, Size size,
        {AppLanguage lang = AppLanguage.en}) async {
      var run = towerStart(
          seed: seed, raceId: 'human', professionId: 'warrior', data: data);
      if (floor > 1) run = run.copyWith(floor: floor);
      SharedPreferences.setMockInitialValues({
        towerRunPrefsKey: jsonEncode(run.toJson()),
        'tutorial_enabled': false,
      });
      usePhone(tester, size);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(RepaintBoundary(
          key: key,
          child: ProviderScope(overrides: [
            fightRandomProvider.overrideWithValue(() => Random(1))
          ], child: const MyApp())));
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
      final c =
          ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));
      await tester.runAsync(
          () => c.read(appLanguageProvider.notifier).setLanguage(lang));
      await settle(4);
      await tapKey('menu_tower');
      await tapKey('tower_continue');
      await tapKey('tower_fight');
      await settle(12);
      final enter = find.text(trFor(lang, 'enter_battle_button'));
      if (enter.evaluate().isNotEmpty) {
        await tester.ensureVisible(enter);
        await tester.pump();
        await tester.tap(enter);
        await settle(14);
      }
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
        File('$shots/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
      });
    }

    final tile = find.byWidgetPredicate((w) =>
        w.key is ValueKey<String> &&
        (w.key! as ValueKey<String>).value.startsWith('die_tile_'));

    towerPanelLayout.value = TowerPanelLayout.ordinary;
    await boot(5, 5, const Size(412, 915));
    // Nothing kept yet: no strip at all (a lone die has none), no faces row.
    expect(find.byKey(const Key('tower_kept_strip')), findsNothing);
    expect(find.text('No die kept'), findsNothing);
    expect(find.byKey(const Key('tower_face_strip')), findsNothing,
        reason: 'the faces row is gone: the long press shows the faces');
    expect(find.textContaining('Drag a die onto a fighter'), findsOneWidget,
        reason: 'the first round of a fight still says how to aim and keep');
    expect(find.byKey(const ValueKey('die_held')), findsNothing);
    await shot('kept-0-412');
    // Pick the die, then tap it again: it is kept, and stays on its board
    // under a solid ring.
    await tester.tap(tile.first);
    await settleRounds(tester, rounds: 8, realMs: 40);
    await tester.tap(tile.first);
    await settleRounds(tester, rounds: 12, realMs: 40);
    expect(find.byKey(const ValueKey('die_held')), findsOneWidget,
        reason: 'the kept die keeps its place, under its ring');
    expect(find.byKey(const Key('tower_kept_strip')), findsNothing);
    await shot('kept-1-412');
    // A double tap puts it back.
    await tester.tap(tile.first);
    await tester.pump(const Duration(milliseconds: 60));
    await tester.tap(tile.first);
    await settleRounds(tester, rounds: 12, realMs: 40);
    expect(find.byKey(const ValueKey('die_held')), findsNothing,
        reason: 'a double tap put it back');
    expect(tester.takeException(), isNull);
  });
}
