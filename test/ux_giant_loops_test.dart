import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/main.dart';
import 'package:narrative_data_app/screens/fight/giant_loops.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/widgets/hero_anim.dart' show heroAnimOn;
import 'package:narrative_data_app/widgets/tap_notice.dart'
    show noticesWaitForTap;
import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/todays_fight_page.dart';
import 'support/tower_data.dart';

// The five other giants on Art's standing loops (v2.10.560): the lantern
// (floor 15), Morrow (20), the hooded giant (25), the Void Sovereign (30), the
// Titan (Descent depth 18). Each is a still (frame 0) and a sheet of the
// frames cropped to the box that ever changes, run by a table of (frame,
// steps). Only the giant moves: the page draws the still, the cell over it.
Future<ui.Image> _load(String path) async {
  final codec = await ui.instantiateImageCodec(File(path).readAsBytesSync());
  return (await codec.getNextFrame()).image;
}

void main() {
  setUp(() => noticesWaitForTap = false);
  tearDown(() {
    noticesWaitForTap = true;
    heroAnimOn = false;
  });
  pinTodaysFightPage();

  test('the five loops: a table of runs that starts at rest and wraps', () {
    expect(giantLoops.keys.toSet(),
        {'lantern', 'morrow', 'shroud', 'void', 'titan'});
    for (final MapEntry(key: id, value: loop) in giantLoops.entries) {
      expect(loop.frameAt(0), 0, reason: '$id starts on the still');
      expect(loop.frameAt(loop.steps), 0, reason: '$id wraps');
      final shown = {for (var i = 0; i < loop.steps; i++) loop.frameAt(i)};
      expect(shown, {for (var i = 0; i < loop.frames; i++) i},
          reason: '$id uses every frame of its sheet');
      expect(loop.loopMs, loop.steps * loop.stepMs);
      expect(loop.loopMs, inInclusiveRange(12000, 14000),
          reason: '$id: a slow loop');
    }
  });

  test('frame 0 of each sheet is the still, pixel for pixel, in its box',
      () async {
    for (final MapEntry(key: id, value: loop) in giantLoops.entries) {
      final still = await _load('assets/visuals/colossus/${loop.still}.png');
      final sheet = await _load('assets/visuals/colossus/${loop.sheet}.png');
      final (bx, by, bw, bh) = loop.box;
      final rows = (loop.frames + loop.cols - 1) ~/ loop.cols;
      expect((still.width, still.height), (180, 320), reason: id);
      expect((sheet.width, sheet.height), (loop.cols * bw, rows * bh),
          reason: '$id: the sheet is its cells');
      expect(sheet.width, lessThanOrEqualTo(2048), reason: '$id: texture');
      final a = (await still.toByteData())!.buffer.asUint8List();
      final b = (await sheet.toByteData())!.buffer.asUint8List();
      for (var y = 0; y < bh; y++) {
        for (var x = 0; x < bw; x++) {
          for (var c = 0; c < 4; c++) {
            expect(b[(y * sheet.width + x) * 4 + c],
                a[((by + y) * 180 + bx + x) * 4 + c],
                reason: '$id: frame 0 differs at $x,$y');
          }
        }
      }
    }
  });

  test('the old layers the loops replace are gone', () {
    for (final old in const [
      'titan_base',
      'titan_head_shoulders',
      'titan_cracks_gold',
      'titan_cracks_gold_bright',
      'titan_hand',
      'crumb_base',
      'crumb_eye_lit',
      'crumb_trickle_4f',
      'hollow_base',
      'hollow_mask',
      'hollow_stairs',
      'hollow_stairs_glow',
      'hollow_sand_column_4f',
      'lantern_base',
      'lantern_glow',
      'lantern_glow_bright',
      'lantern_flame_6f',
      'lantern_head',
      'shroud_base',
      'shroud_head',
      'shroud_snow_8f',
    ]) {
      expect(File('assets/visuals/colossus/$old.png').existsSync(), isFalse,
          reason: old);
    }
    // The strikes of Morrow's hand and the Sovereign's arm stay code.
    for (final kept in const ['crumb_hand', 'hollow_arm']) {
      expect(File('assets/visuals/colossus/$kept.png').existsSync(), isTrue);
    }
  });

  for (final (floor, loopId) in [
    (15, 'lantern'),
    (20, 'morrow'),
    (25, 'shroud'),
    (30, 'void'),
  ]) {
    testWidgets('floor $floor: the giant moves; Reduce Motion keeps the still',
        (tester) async {
      heroAnimOn = true;
      rootBundle.clear();
      InkSprites.reset();
      await tester.runAsync(loadAppFonts);
      mockTts();
      final data = towerDataFromAssets();
      final run = towerStart(
              seed: 5, raceId: 'human', professionId: 'warrior', data: data)
          .copyWith(floor: floor, events: 0, crest: 0);
      SharedPreferences.setMockInitialValues({
        towerRunPrefsKey: jsonEncode(run.toJson()),
        'tutorial_enabled': false
      });
      usePhone(tester, const Size(384, 832));
      await tester.pumpWidget(const ProviderScope(child: MyApp()));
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
      expect(find.byKey(const Key('colossus_dice_zone')), findsOneWidget);
      final loop = giantLoops[loopId]!;

      int frameShown() {
        final shown = <int>[];
        for (var i = 0; i < loop.frames; i++) {
          if (find.byKey(Key('${loop.name}_frame_$i')).evaluate().isNotEmpty) {
            shown.add(i);
          }
        }
        // (the page's side copies on a wide screen show the same frame)
        expect(shown.length, lessThanOrEqualTo(1), reason: '$shown');
        return shown.isEmpty ? -1 : shown.single;
      }

      // The back arrow and the floor's word stand side by side.
      final back = find.byKey(const Key('fight_direct_back'));
      if (back.evaluate().isNotEmpty) {
        expect(
            tester.getRect(back).overlaps(
                tester.getRect(find.byKey(const Key('colossus_floor_tag')))),
            isFalse);
      }
      // The loop runs: the frame changes within a breath.
      final first = frameShown();
      expect(first, inInclusiveRange(0, loop.frames - 1));
      var moved = false;
      for (var ms = 0; ms < 8000 && !moved; ms += 100) {
        await tester.pump(const Duration(milliseconds: 100));
        moved = frameShown() != first;
      }
      expect(moved, isTrue, reason: '${loop.name} moves');
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
      await tester.pump(); // the setting reaches the page
      await tester.pump();
      for (var ms = 0; ms < 6000; ms += 200) {
        await tester.pump(const Duration(milliseconds: 200));
        expect(frameShown(), 0, reason: 'still at $ms ms');
      }
      await tester.pumpWidget(const SizedBox());
    });
  }
}
