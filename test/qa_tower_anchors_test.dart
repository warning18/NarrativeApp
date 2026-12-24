// QA guard (the user's feedback on v2.10.302, fixed in v2.10.303): the hit
// point of an effect lands inside the sprite of the foe it targets, in every
// set-up and on every phone. The strokes, auras and floats ask
// globalRectOf(figure), which answers from FigureAnchors: this plays the
// Tower's real fight, on the rival floor the user reported (seed 708856306,
// floor 2: the inquisition's warden, ambush) and on a fight of three foes, at
// 384 and at 320 wide, and checks each figure the fight draws: it wears an
// anchor, its sprite box is on the screen and clear of the other figures', and
// every anchor and the point an effect asks for fall inside that box. A
// panel too narrow to draw a foe has no anchor (its card is the target): the
// counts below are what the fights draw today, never fewer.
// UX's ux_figure_anchors_test holds the registry on a bare row of figures.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/fight_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_bonfire.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/widgets/combat_vfx.dart';
import 'package:narrative_data_app/widgets/fight_figures.dart'
    show foeHasFightFigure;
import 'package:narrative_data_app/widgets/figure_anchors.dart';

import 'support/bundle.dart';
import 'support/fonts.dart';
import 'support/tower_screens_152.dart';
import 'support/todays_fight_page.dart';

void main() {
  pinTodaysFightPage();
  freshBundlePerTest();
  setUp(() {
    // The sprites' cache is per test (the 320 rival's foe stayed unloaded
    // when an earlier test had filled it).
    InkSprites.reset();
    towerBonfireOn = true;
    towerAmbushSkipsFire = true;
  });
  tearDown(() {
    towerBonfireOn = false;
    towerAmbushSkipsFire = false;
  });

  /// The three-foe floor of the live rules (found by scanning).
  TowerRun? threeFoes() {
    for (var seed = 1; seed < 200; seed++) {
      for (var floor = 4; floor < 30; floor++) {
        final r = climb152(seed, events: 0).copyWith(floor: floor);
        final plan = towerFloorOf(r, data152);
        if (plan.kind == TowerFloorKind.fight && plan.enemyIds.length == 3) {
          return r;
        }
      }
    }
    return null;
  }

  Future<void> check(WidgetTester tester, TowerRun run, double width,
      {required int least, required int sprites}) async {
    await tester.runAsync(loadAppFonts);
    final rig = Rig152(tester, '/tmp/qa_anchors', AppLanguage.en);
    await rig.boot(runPrefs152(run, arrival: true), size: Size(width, 832));
    await rig.openTower();
    // The fight opens by itself on an ambush floor, by Fight elsewhere.
    for (var i = 0; i < 100; i++) {
      if (find.byType(FightScreen).evaluate().isNotEmpty) break;
      if (rig.has('tower_ambush_banner')) {
        await tester.tap(find.byKey(const Key('tower_ambush_banner')));
      } else if (rig.has('tower_event_rival')) {
        await rig.tapKey('tower_fight');
      } else if (rig.has('tower_fight')) {
        await rig.tapKey('tower_fight');
      } else if (rig.has('tower_foe_banner')) {
        // By the bonfire the flag is the way in (v2.10.403): two taps.
        await tester.tap(find.byKey(const Key('tower_foe_banner')));
        await tester.pump(const Duration(milliseconds: 80));
        await tester.tap(find.byKey(const Key('tower_foe_banner')));
      }
      await tester.pump(const Duration(milliseconds: 100));
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)));
    }
    expect(find.byType(FightScreen), findsOneWidget, reason: 'no fight');
    // The set-up's page first: Enter the battle.
    expect(rig.has('fight_enter_battle'), isTrue, reason: 'no set-up page');
    await tester.ensureVisible(find.byKey(const Key('fight_enter_battle')));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.byKey(const Key('fight_enter_battle')));
    await tester.pump(const Duration(milliseconds: 200));
    // The sprites load off the main loop.
    for (var i = 0;
        i < 80 &&
            FigureAnchors.figures.where(FigureAnchors.hasSprite).length <
                sprites;
        i++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 150)));
      await tester.pump(const Duration(milliseconds: 100));
    }
    final screen = Offset.zero & Size(width, 832);
    final keys = FigureAnchors.figures.toList();
    // Every fighter answers to anchors: on its sprite, else on its card (a foe
    // with no fight art, v2.10.304).
    expect(keys.length, least,
        reason: 'fighters wearing an anchor at $width: ${keys.length}');
    expect(keys.where(FigureAnchors.hasSprite).length, sprites,
        reason: 'fighters on a sprite at $width');
    final boxes = <Rect>[];
    for (final k in keys) {
      final box = FigureAnchors.boxOf(k);
      expect(box, isNotNull, reason: 'a figure with no sprite box');
      expect(box!.isEmpty, isFalse, reason: 'an empty sprite box');
      expect(
          screen.inflate(1).contains(box.topLeft) &&
              screen.inflate(1).contains(box.bottomRight),
          isTrue,
          reason: 'a sprite box off the screen at $width: $box');
      for (final a in FigureAnchor.values) {
        final p = FigureAnchors.pointOf(k, a)!;
        expect(box.inflate(0.5).contains(p), isTrue,
            reason: '$a of a figure outside its sprite at $width: $p $box');
      }
      final body = FigureAnchors.bodyOf(k)!;
      expect(box.inflate(0.5).contains(body.center), isTrue);
      // The point every effect asks for.
      final hit = globalRectOf(k)!;
      expect(box.inflate(0.5).contains(hit.center), isTrue,
          reason: 'the hit point is outside the sprite at $width: '
              '${hit.center} $box');
      boxes.add(box);
    }
    for (var i = 0; i < boxes.length; i++) {
      for (var j = i + 1; j < boxes.length; j++) {
        final o = boxes[i].intersect(boxes[j]);
        expect(
            o.width <= 0 ||
                o.height <= 0 ||
                o.width * o.height < 0.15 * boxes[i].width * boxes[i].height,
            isTrue,
            reason: 'two sprites on top of each other at $width: '
                '${boxes[i]} ${boxes[j]}');
      }
    }
  }

  for (final width in [384.0, 320.0]) {
    testWidgets(
        'the rival fight, ambush, at ${width.toInt()}: hits land on '
        'the sprites', (tester) async {
      final run = climb152(708856306).copyWith(floor: 2);
      // The hero and the rival, a sprite each, at both widths.
      await check(tester, run, width, least: 2, sprites: 2);
    });

    testWidgets(
        'a fight of three foes at ${width.toInt()}: hits land on the '
        'sprites', (tester) async {
      final run = threeFoes();
      expect(run, isNotNull, reason: 'no three-foe floor');
      // The hero and every foe wear anchors; a foe with no fight art stands
      // on its card (v2.10.304), the rest on their sprite.
      final foes = towerFloorOf(run!, data152).enemyIds;
      await check(tester, run, width,
          least: 1 + foes.length,
          sprites: 1 + foes.where(foeHasFightFigure).length);
    });
  }
}
