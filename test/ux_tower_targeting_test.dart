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
import 'package:narrative_data_app/screens/fight_screen.dart'
    show towerTagsUnderH;
import 'package:narrative_data_app/screens/tower/ink/ink_kit.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';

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
    'a die aimed at a figure, ghosted on the bar, dragged onto another',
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
        // On rules 17, the floor-by-floor sky this case was written on (rules
        // 18 deals the sky in spells; nothing else differs).
        var run = towerStart(
          seed: seed,
          raceId: 'human',
          professionId: 'warrior',
          rules: 17,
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

      // No text on screen is a raw string key ("fight_odds_dodge") or carries
      // one (a key that has no string shows as itself).
      void noRawKeys(String where) {
        final raw = RegExp(r'\b[a-z]+(_[a-z0-9]+)+\b');
        for (final t in tester.widgetList<Text>(find.byType(Text))) {
          final text = t.data ?? t.textSpan?.toPlainText() ?? '';
          expect(
            raw.hasMatch(text),
            isFalse,
            reason: '$where: "$text" looks like a missing string',
          );
        }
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

      final tile = find.byWidgetPredicate(
        (w) =>
            w.key is ValueKey<String> &&
            (w.key! as ValueKey<String>).value.startsWith('die_tile_'),
      );

      // One foe, a picked die (the ordinary panels, as a floor 5 warden would
      // have the boss scene).
      towerPanelLayout.value = TowerPanelLayout.ordinary;
      await boot(5, 5, const Size(412, 915));
      expect(
        find.byKey(const Key('tower_odds_dodge')),
        findsOneWidget,
        reason: 'the hero\'s odds stand on its panel',
      );
      expect(find.byKey(const Key('tower_odds_crit')), findsOneWidget);
      expect(
        find.byKey(const Key('tower_eye_enemy_0')),
        findsOneWidget,
        reason: 'an eye for the foe',
      );
      expect(
        find.byKey(const Key('figure_aimed_foe_0')),
        findsNothing,
        reason: 'no die picked yet',
      );
      await tester.tap(tile.first);
      await settleRounds(tester, rounds: 12, realMs: 40);
      expect(
        find.byKey(const Key('figure_aimed_foe_0')),
        findsOneWidget,
        reason: 'the picked die aims at the foe\'s figure',
      );
      // The foe's bar says the blow (the user's OK of 6 Dec, "just show what
      // will happen on the health bar"): its pale end, "34 » 29 / 34" inside
      // and "-5" at its end; no tag box and no arrow.
      expect(find.byKey(const Key('tower_bar_ghost')), findsNothing);
      expect(find.byKey(const Key('tower_bar_ghost_tag')), findsNothing);
      expect(
        find.textContaining('»'),
        findsWidgets,
        reason: 'the bar reads "current » after / max"',
      );
      expect(find.byKey(const Key('foe_blow_preview')), findsOneWidget);
      expect(
        find.byKey(const Key('fight_aim_line')),
        findsNothing,
        reason: 'no arrows in the Tower',
      );
      noRawKeys('one foe');
      await shot('targeting-one-412');
      expect(tester.takeException(), isNull);

      // A pack of two: the die dragged onto the other foe.
      towerPanelLayout.value = null;
      await boot(3, 23, const Size(412, 915));
      await tester.tap(tile.first);
      await settleRounds(tester, rounds: 12, realMs: 40);
      final first = find.byKey(const Key('figure_aimed_foe_0'));
      expect(first, findsOneWidget);
      expect(
        find.byKey(const Key('tower_threat_enemy_0')),
        findsNothing,
        reason: 'no arrow from the foe to the hero it will strike',
      );
      expect(find.byKey(const Key('tower_threat_enemy_1')), findsNothing);
      expect(
        find.byKey(const Key('figure_hit_0')),
        findsOneWidget,
        reason: 'the hero under the blow is tinted',
      );
      await shot('targeting-pack-412');
      // Drag the die to the second foe's figure.
      final foes = find.byWidgetPredicate(
        (w) =>
            w.key is ValueKey<String> &&
            (w.key! as ValueKey<String>).value.startsWith('fight_figure_'),
      );
      expect(foes.evaluate().length, greaterThanOrEqualTo(2));
      final secondAt = tester
          .getCenter(find.byKey(const Key('figure_drop_foe_1')))
          .translate(0, 0);
      final gesture = await tester.startGesture(
        tester.getCenter(tile.first),
        pointer: 7,
      );
      await tester.pump(const Duration(milliseconds: 50));
      await gesture.moveTo(
        secondAt,
        timeStamp: const Duration(milliseconds: 200),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(
        find.byKey(const Key('figure_over_foe_1')),
        findsOneWidget,
        reason: 'the figure under the die is lit',
      );
      expect(
        find.byKey(const Key('figure_takes_foe_0')),
        findsOneWidget,
        reason: 'the other foe is marked as taking the drop',
      );
      noRawKeys('dragging');
      await shot('targeting-drag-412');
      await gesture.up();
      await settleRounds(tester, rounds: 12, realMs: 40);
      expect(
        find.byKey(const Key('figure_aimed_foe_1')),
        findsOneWidget,
        reason: 'the drop aimed the die at the second foe',
      );
      expect(find.byKey(const Key('figure_aimed_foe_0')), findsNothing);
      expect(
        find.byKey(const Key('figure_takes_foe_0')),
        findsNothing,
        reason: 'the marks of the drag are gone once it is dropped',
      );
      await shot('targeting-dropped-412');

      // 360, and French at 360 and 320: the odds plates fit between the hero
      // and the panel's edge (a board at least towerTagsUnderH tall, where they
      // stand). A shorter board (320 x 640) has slim panels and no plates
      // (2.10.432, the user's go on the short-board picture): the aim still
      // shows on the foe's bar.
      for (final (name, lang, size) in [
        ('pack-360', AppLanguage.en, const Size(360, 800)),
        ('pack-fr-360', AppLanguage.fr, const Size(360, 800)),
        // A room of towerTagsUnderH: the app keeps 12 dp at the foot
        // (main.dart), so the screen is 12 taller.
        ('pack-fr-320', AppLanguage.fr, const Size(320, towerTagsUnderH + 12)),
        ('pack-fr-320-short', AppLanguage.fr, const Size(320, 640)),
      ]) {
        await boot(3, 23, size, lang: lang);
        await tester.tap(tile.first);
        await settleRounds(tester, rounds: 12, realMs: 40);
        if (size.height - 12 < towerTagsUnderH) {
          expect(
            find.byKey(const Key('tower_odds_dodge')),
            findsNothing,
            reason: '$name: a short board shows no odds plates',
          );
          expect(
            find.byKey(const Key('foe_blow_preview')),
            findsWidgets,
            reason: '$name: the picked die\'s blow shows on the foe\'s bar',
          );
        } else {
          final plates = tester.getRect(
            find.byKey(const Key('tower_odds_dodge')),
          );
          final last = find.byKey(const Key('tower_odds_crit'));
          expect(
            plates.left,
            greaterThan(60),
            reason: '$name: the plates clear the hero',
          );
          expect(
            tester.getRect(last).right,
            lessThan(size.width - 8),
            reason: '$name: the plates end inside the panel',
          );
        }
        noRawKeys(name);
        if (size.width < 340) {
          // A board too short for the hint and the dice: no word of the die
          // tile lies under the hint (the face's name and number showed
          // through it).
          // The line under the dice: the hint, or the face tip in its place
          // (a board tall enough to keep the tip off the Kept strip).
          final hintText = find.text(trFor(lang, 'dice_picked_hint'));
          final hint = tester.getRect(
            hintText.evaluate().isNotEmpty
                ? hintText
                : find.byKey(const Key('fight_face_tip')),
          );
          for (final e
              in find
                  .descendant(of: tile.first, matching: find.byType(Text))
                  .evaluate()) {
            expect(
              tester.getRect(find.byWidget(e.widget)).overlaps(hint),
              isFalse,
              reason: '$name: a word of the die tile is under the hint',
            );
          }
        }
        await shot('targeting-$name');
        expect(tester.takeException(), isNull);
      }
    },
  );
}
