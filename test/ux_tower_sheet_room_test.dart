// The Tower's dice sheet (P3b, 2.10.458): the die stays whole inside its board
// at 360 x 640, 360 x 700 and 360 x 740, with a pack of three and with a boss,
// and the Fureur chips stay on the screen (no kept strip while nothing is
// kept, the odds in the hero's sheet: the zones round).
import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/main.dart';
import 'package:narrative_data_app/widgets/fight_board.dart';
import 'package:narrative_data_app/providers/fight_random_provider.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_kit.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';

import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

void main() {
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
  });
  tearDown(() => towerPanelLayout.value = null);

  testWidgets('the die is whole on its board: a pack of three, a boss',
      (tester) async {
    await tester.runAsync(loadAppFonts);
    mockTts();
    WidgetsApp.debugAllowBannerOverride = false;
    for (final (name, shape) in [
      ('pack3', TowerPanelLayout.ordinary),
      ('boss', TowerPanelLayout.boss),
    ]) {
      for (final (w, h, scale) in const [
        (360.0, 640.0, 1.0),
        (360.0, 700.0, 1.0),
        (360.0, 740.0, 1.0),
        (320.0, 640.0, 1.3),
      ]) {
        towerPanelLayout.value = shape;
        final data = towerDataFromAssets();
        var run = towerStart(
            seed: 5, raceId: 'human', professionId: 'warrior', data: data);
        var pick = 5;
        if (name == 'pack3') {
          for (var f = 1; f <= 30; f++) {
            final fl = towerFloorOf(run.copyWith(floor: f), data);
            if (fl.enemyIds.length == 3 && !fl.elitePack) {
              pick = f;
              break;
            }
          }
        }
        run = run.copyWith(floor: pick, events: 0);
        SharedPreferences.setMockInitialValues({
          towerRunPrefsKey: jsonEncode(run.toJson()),
          'tutorial_enabled': false,
        });
        usePhone(tester, Size(w, h));
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await tester.pumpWidget(ProviderScope(
            overrides: [fightRandomProvider.overrideWithValue(() => Random(1))],
            child: const MyApp()));
        Future<void> settle([int n = 8]) =>
            settleRounds(tester, rounds: n, realMs: 40);
        Future<void> tapKey(String k) async {
          final f = find.byKey(Key(k));
          if (f.evaluate().isEmpty) return;
          await tester.ensureVisible(f.first);
          await tester.pump();
          await tester.tap(f.first);
          await settle(10);
        }

        await settle(12);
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
        final roll = find.text('Roll Dice');
        if (roll.evaluate().isNotEmpty) {
          await tester.tap(roll.first);
          await settle(40);
        }
        final board = tester.getRect(find.byType(FightBoardSurface).first);
        final die = find.byWidgetPredicate((w) =>
            w.key is ValueKey<String> &&
            (w.key! as ValueKey<String>).value.startsWith('die_cube_'));
        expect(die, findsWidgets, reason: '$name at ${w}x$h: a die');
        final r = tester.getRect(die.first);
        expect(r.top, greaterThanOrEqualTo(board.top - 1),
            reason: '$name at ${w}x$h: the die is not cut at the top');
        expect(r.bottom, lessThanOrEqualTo(board.bottom + 1),
            reason: '$name at ${w}x$h: the die is not cut at the bottom');
        expect(find.byKey(const Key('tower_kept_strip')), findsNothing,
            reason: '$name at ${w}x$h: no strip while nothing is kept');
        expect(
            find.text('FUREUR').evaluate().length +
                find.text('FURY').evaluate().length,
            greaterThan(0),
            reason: '$name at ${w}x$h: the class bar');
        // No chip and no armour box is sliced by its panel's frame.
        final panels = find.byType(InkSlantPanel);
        if (panels.evaluate().length >= 2) {
          final foePanel = tester.getRect(panels.at(0));
          final heroPanel = tester.getRect(panels.at(1));
          for (final row
              in find.byKey(const Key('fight_plate_effects')).evaluate()) {
            final r = tester.getRect(find.byWidget(row.widget));
            final panel = r.center.dy < foePanel.bottom ? foePanel : heroPanel;
            expect(r.bottom, lessThanOrEqualTo(panel.bottom - 4),
                reason: '$name at ${w}x$h: a chip row is whole');
          }
          for (final box in find
              .byWidgetPredicate(
                  (x) => x.key is Key && '${x.key}'.contains('armour_chip_'))
              .evaluate()) {
            final r = tester.getRect(find.byWidget(box.widget));
            expect(r.bottom, lessThanOrEqualTo(heroPanel.bottom - 4),
                reason: '$name at ${w}x$h: the armour box is whole');
          }
        }
        expect(tester.takeException(), isNull, reason: '$name at ${w}x$h');
        await tester.pumpWidget(const SizedBox());
      }
    }
  });
}
