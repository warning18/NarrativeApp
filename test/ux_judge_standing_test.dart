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
import 'package:narrative_data_app/screens/fight_screen.dart'
    show judgeStandingFrameAt, judgeStandingSteps;
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/widgets/hero_anim.dart' show heroAnimOn;
import 'package:narrative_data_app/widgets/tap_notice.dart'
    show noticesWaitForTap;
import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/todays_fight_page.dart';
import 'support/tower_data.dart';

// The Blank Judge standing (v2.10.558, Art's hand-off giant-judge-standing):
// the floor 10 giant is the standing drawing on a 24 s loop of nine frames;
// the still with Reduce Motion.
void main() {
  setUp(() => noticesWaitForTap = false);
  tearDown(() {
    noticesWaitForTap = true;
    heroAnimOn = false;
  });
  pinTodaysFightPage();
  test('the loop: 240 steps of 100 ms (24 s), rest, two breaths, the chain',
      () {
    expect(judgeStandingSteps, 240);
    expect(judgeStandingFrameAt(0), 0, reason: 'it starts at rest');
    expect(judgeStandingFrameAt(15), 1, reason: 'the first breath begins');
    expect(judgeStandingFrameAt(240), 0, reason: 'and wraps');
    final shown = {for (var i = 0; i < 240; i++) judgeStandingFrameAt(i)};
    expect(shown, {0, 1, 2, 3, 4, 5, 6, 7, 8}, reason: 'every frame is used');
  });

  test('the still, the strip and the old drawing', () async {
    expect(File('assets/visuals/colossus/judge_standing.png').existsSync(),
        isTrue);
    expect(File('assets/visuals/colossus/judge_standing_9f.png').existsSync(),
        isTrue);
    // The leaning drawing is gone from the game.
    for (final old in const [
      'judge_base',
      'judge_head',
      'judge_chains_sway_4f'
    ]) {
      expect(File('assets/visuals/colossus/$old.png').existsSync(), isFalse,
          reason: old);
    }
    // The rest frame (frame 0 of the strip) is the still, pixel for pixel.
    Future<ui.Image> load(String path) async {
      final codec =
          await ui.instantiateImageCodec(File(path).readAsBytesSync());
      return (await codec.getNextFrame()).image;
    }

    final still = await load('assets/visuals/colossus/judge_standing.png');
    final strip = await load('assets/visuals/colossus/judge_standing_9f.png');
    expect(still.width, 180);
    expect(strip.width, 180 * 9);
    final a = (await still.toByteData())!.buffer.asUint8List();
    final b = (await strip.toByteData())!.buffer.asUint8List();
    for (var y = 0; y < 320; y++) {
      for (var x = 0; x < 180; x++) {
        for (var c = 0; c < 4; c++) {
          expect(b[(y * strip.width + x) * 4 + c], a[(y * 180 + x) * 4 + c],
              reason: 'rest frame differs at $x,$y');
        }
      }
    }
  });

  testWidgets(
      'the Blank Judge stands and breathes on Art\'s loop; Reduce Motion keeps the still',
      (tester) async {
    heroAnimOn = true;
    rootBundle.clear();
    InkSprites.reset();
    await tester.runAsync(loadAppFonts);
    mockTts();
    final data = towerDataFromAssets();
    final run = towerStart(
            seed: 5, raceId: 'human', professionId: 'warrior', data: data)
        .copyWith(floor: 10, events: 0, crest: 0);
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
    await tester.runAsync(
        () => c.read(appLanguageProvider.notifier).setLanguage(AppLanguage.en));
    await settle(4);
    await tapKey('menu_tower');
    await tapKey('tower_continue');
    await tapKey('tower_fight');
    await settle(12);
    expect(find.byKey(const Key('colossus_dice_zone')), findsOneWidget);
    // The back arrow of the direct path and the floor's word stand side by
    // side, never one on the other.
    final back = find.byKey(const Key('fight_direct_back'));
    if (back.evaluate().isNotEmpty) {
      final arrow = tester.getRect(back);
      final tag = tester.getRect(find.byKey(const Key('colossus_floor_tag')));
      expect(arrow.overlaps(tag), isFalse,
          reason: 'the arrow $arrow lies on the floor word $tag');
    }

    int frameShown() {
      for (var i = 0; i < 9; i++) {
        if (find.byKey(Key('judge_standing_frame_$i')).evaluate().isNotEmpty) {
          return i;
        }
      }
      return -1;
    }

    // At the start the loop rests (frame 0); a breath later it has moved.
    expect(frameShown(), 0);
    var moved = false;
    for (var ms = 0; ms < 5000 && !moved; ms += 100) {
      await tester.pump(const Duration(milliseconds: 100));
      moved = frameShown() > 0;
    }
    expect(moved, isTrue, reason: 'the Judge breathes');
    // Reduce Motion: the still, whatever the time.
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    for (var ms = 0; ms < 8000; ms += 200) {
      await tester.pump(const Duration(milliseconds: 200));
      expect(frameShown(), 0, reason: 'still at $ms ms');
    }
    await tester.pumpWidget(const SizedBox());
  });
}
