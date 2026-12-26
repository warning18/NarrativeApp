// Layouts of the Tower fight's two panels by kind of fight; with UX_SHOTS=<folder> it also saves pictures. the Tower fight's two fighter panels (the
// foe's and "You") in several layouts, on the real app at 412 wide:
// today, cut corners, a slanted gutter, offset with the foe breaking out of
// its frame, a burst edge (wardens and bosses: floor 5) and a brush-ink
// border. Names, HP, the Heat chip and the info buttons stay where they are.
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/screens/fight_screen.dart'
    show towerPanelSpare;
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/main.dart';
import 'package:narrative_data_app/providers/fight_random_provider.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_kit.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';

import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/todays_fight_page.dart';
import 'support/tower_data.dart';

void main() {
  pinTodaysFightPage();
  final shots = Platform.environment['UX_SHOTS'];
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
  });
  tearDown(() => towerPanelLayout.value = null);

  // layout, floor, width, what the two panels look like (foe, you).
  for (final (shape, floor, w) in [
    (null, 1, 412.0),
    (TowerPanelLayout.elite, 1, 412.0),
    (null, 5, 412.0),
    (TowerPanelLayout.boss, 1, 360.0),
    (TowerPanelLayout.rival, 1, 412.0),
    (TowerPanelLayout.rival, 1, 360.0),
  ]) {
    testWidgets('panel layout ${shape?.name ?? 'own'} (floor $floor, $w)',
        (tester) async {
      await tester.runAsync(loadAppFonts);
      mockTts();
      towerPanelLayout.value = shape;
      final data = towerDataFromAssets();
      var run = towerStart(
          seed: 5,
          raceId: 'human',
          professionId: 'warrior',
          data: data,
          events: 0,
          rules: 1);
      if (floor > 1) run = run.copyWith(floor: floor);
      SharedPreferences.setMockInitialValues({
        towerRunPrefsKey: jsonEncode(run.toJson()),
        'tutorial_enabled': false,
      });
      final key = GlobalKey();
      usePhone(tester, Size(w, 860));
      await tester.pumpWidget(RepaintBoundary(
          key: key,
          child: ProviderScope(
              // A seeded roll: the foe is never an Elite by chance, so the
              // fight's own layout is the same on every run.
              overrides: [
                fightRandomProvider.overrideWithValue(() => Random(1))
              ],
              child: const MyApp())));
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
      await tester.runAsync(() =>
          c.read(appLanguageProvider.notifier).setLanguage(AppLanguage.en));
      await settle(4);
      await tapKey('menu_tower');
      await tapKey('tower_continue');
      await tapKey('tower_fight');
      await settle(12);
      final enter = find.text('Enter Battle');
      if (enter.evaluate().isNotEmpty) {
        await tester.ensureVisible(enter);
        await tester.pump();
        await tester.tap(enter);
        await settle(14);
      }
      expect(tester.takeException(), isNull);
      final panels = tester
          .widgetList<InkSlantPanel>(find.byType(InkSlantPanel))
          .map((p) => p.size)
          .toList();
      expect(panels.length, 2, reason: 'a foe panel and a party panel');
      final total = panels[0].height + panels[1].height;
      final kind = shape ?? (floor == 5 ? TowerPanelLayout.boss : null);
      switch (kind) {
        case null:
          // A tall phone's spare height goes to the panels (towerPanelSpare).
          expect(panels[0].height, lessThan(140 + towerPanelSpare(860)));
        case TowerPanelLayout.ordinary:
          break;
        case TowerPanelLayout.elite:
          expect(panels[0].height, greaterThan(150));
          // A small step (a fifth taller), nothing like the boss's two-to-one.
          expect(panels[0].height, lessThan(panels[1].height * 1.8));
        case TowerPanelLayout.boss:
          expect(panels[0].height, greaterThan(panels[1].height * 2));
        case TowerPanelLayout.rival:
          // Side by side: the two panels as tall as the whole area.
          expect(panels[0].height, panels[1].height);
          expect(panels[0].height, greaterThan(total * 0.45));
          expect(panels[0].width + panels[1].width, lessThan(w));
          // The player on the left, the rival on the right (the user's ask).
          final left = tester.getCenter(find.byType(InkSlantPanel).first).dx;
          final rightX = tester.getCenter(find.byType(InkSlantPanel).last).dx;
          expect(left, lessThan(rightX));
          expect(
              find.descendant(
                  of: find.byType(InkSlantPanel).first,
                  matching: find.text('You')),
              findsOneWidget,
              reason: 'the player stands on the left in the rival layout');
      }
      if (shots == null) return;
      Directory(shots).createSync(recursive: true);
      await tester.runAsync(() async {
        final render =
            key.currentContext!.findRenderObject() as RenderRepaintBoundary;
        final image = await render.toImage(pixelRatio: 2);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        File('$shots/layout-${shape?.name ?? 'own'}-f$floor-${w.toInt()}.png')
            .writeAsBytesSync(bytes!.buffer.asUint8List());
      });
    });
  }
}
