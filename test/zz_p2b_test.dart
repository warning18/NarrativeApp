import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/screens/tower/tower_bonfire.dart' show towerBonfireOn;
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_foe_banner.dart' show p551NoNames;
import 'package:narrative_data_app/screens/tower/tower_pouch_step.dart' show towerPouchTakeOn, towerPouchUnlaceOn;
import 'support/fonts.dart';
import 'support/tower_screens_152.dart';

const out = '/tmp/claude-0/s/340332922919/scratchpad/p2shots';

void main() {
  Future<void> snap(WidgetTester t, Rig152 rig, String name) async {
    await t.pump(const Duration(milliseconds: 300));
    final b = await t.runAsync(() async {
      final o = rig.boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final i = await o.toImage(pixelRatio: 2);
      return i.toByteData(format: ui.ImageByteFormat.png);
    });
    File('$out/$name.png').writeAsBytesSync(b!.buffer.asUint8List());
  }

  Future<void> doubleTap(WidgetTester t, Finder f) async {
    final at = t.getCenter(f);
    await t.tapAt(at);
    await t.pump(kDoubleTapMinTime + const Duration(milliseconds: 20));
    await t.tapAt(at);
    await t.pump(kDoubleTapTimeout + const Duration(milliseconds: 50));
  }

  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
    towerPouchTakeOn = true;
    towerPouchUnlaceOn = true;
    towerBonfireOn = true;
  });
  tearDown(() {
    towerPouchTakeOn = false;
    towerPouchUnlaceOn = false;
    towerBonfireOn = false;
    p551NoNames = p551NoBag = p551Ladder = false;
  });

  for (final proposed in [false, true]) {
    testWidgets('fire ${proposed ? 'new' : 'today'}', (t) async {
      await t.runAsync(loadAppFonts);
      p551NoNames = p551NoBag = p551Ladder = proposed;
      final rig = Rig152(t, out, AppLanguage.en);
      final base = climb152(1851774021, calling: 'cleric').copyWith(floor: 3);
      final full = base.copyWith(health: towerHeroOf(base, data152).maxHealth - 6);
      final won = towerAfterFight(full, data152, won: true, healthLeft: full.health);
      await rig.boot(runPrefs152(won), size: const Size(384, 832));
      await rig.openTower();
      await rig.settle(30);
      final tag = proposed ? 'new' : 'today';
      await snap(t, rig, 'e1_fire_$tag');
      if (proposed) {
        await doubleTap(t, find.byKey(const Key('tower_hero_tap')));
        await rig.settle(20);
        await snap(t, rig, 'e2_fire_panel_$tag');
      }
    });
  }

  for (final proposed in [false, true]) {
    testWidgets('cleared ${proposed ? 'new' : 'today'}', (t) async {
      await t.runAsync(loadAppFonts);
      towerBonfireOn = false;
      p551NoNames = p551NoBag = p551Ladder = proposed;
      final rig = Rig152(t, out, AppLanguage.en);
      final base = climb152(7, calling: 'cleric').copyWith(floor: 3);
      final full = base.copyWith(health: towerHeroOf(base, data152).maxHealth);
      final won = towerAfterFight(full, data152, won: true, healthLeft: full.health);
      await rig.boot(runPrefs152(won), size: const Size(384, 832));
      await rig.openTower();
      await rig.settle(30);
      final tag = proposed ? 'new' : 'today';
      await snap(t, rig, 'f1_cleared_$tag');
      if (proposed) {
        await t.tap(find.byKey(const Key('p551_hero_button')));
        await rig.settle(20);
        await snap(t, rig, 'f2_cleared_panel_$tag');
      }
    });
  }
}
