import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/screens/tower/tower_bonfire.dart' show towerBonfireOn;
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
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

  setUp(() { rootBundle.clear(); InkSprites.reset(); });

  testWidgets('start new', (t) async {
    await t.runAsync(loadAppFonts);
    final rig = Rig152(t, out, AppLanguage.en);
    await rig.boot({}, size: const Size(384, 832));
    await rig.tapKey('menu_tower');
    await rig.settle(10);
    await snap(t, rig, 'a1_start_new');
    await rig.tapKey('tower_climb', rounds: 30);
    await rig.settle(20);
    await snap(t, rig, 'a2_after_climb');
  });

  testWidgets('start in progress', (t) async {
    await t.runAsync(loadAppFonts);
    final rig = Rig152(t, out, AppLanguage.en);
    final run = climb152(7, calling: 'cleric').copyWith(floor: 6);
    await rig.boot(runPrefs152(run), size: const Size(384, 832));
    await rig.tapKey('menu_tower');
    await rig.settle(10);
    await snap(t, rig, 'a3_start_run');
  });

  testWidgets('floors', (t) async {
    await t.runAsync(loadAppFonts);
    towerBonfireOn = true;
    addTearDown(() => towerBonfireOn = false);
    final rig = Rig152(t, out, AppLanguage.en);
    final base = climb152(7, calling: 'cleric');
    final at3 = landing152(base, 2);
    await rig.boot(runPrefs152(at3), size: const Size(384, 832));
    await rig.openTower();
    await rig.settle(30);
    await snap(t, rig, 'b1_floor3_landing');
    final bag = find.byKey(const Key('tower_hero_tap'));
    if (bag.evaluate().isNotEmpty) {
      await t.tap(bag, warnIfMissed: false);
      await t.pump(const Duration(milliseconds: 60));
      await t.tap(bag, warnIfMissed: false);
      await rig.settle(20);
      await snap(t, rig, 'b2_hero_doubletap');
    }
  });

  testWidgets('won floor 3', (t) async {
    await t.runAsync(loadAppFonts);
    towerPouchTakeOn = true;
    towerPouchUnlaceOn = true;
    towerBonfireOn = true;
    addTearDown(() {
      towerPouchTakeOn = false;
      towerPouchUnlaceOn = false;
      towerBonfireOn = false;
    });
    final rig = Rig152(t, out, AppLanguage.en);
    final base = climb152(1851774021, calling: 'cleric').copyWith(floor: 3);
    final full = base.copyWith(health: towerHeroOf(base, data152).maxHealth);
    final won = towerAfterFight(full, data152, won: true, healthLeft: full.health);
    await rig.boot(runPrefs152(won), size: const Size(384, 832));
    await rig.openTower();
    await rig.settle(30);
    await snap(t, rig, 'd1_won3');
    for (var i = 0; i < 4; i++) {
      if (rig.has('tower_pouch_step')) break;
      await rig.settle(10);
    }
    await snap(t, rig, 'd2_won3_more');
    for (var i = 0; i < 3; i++) {
      final f = find.text('Continue the climb');
      if (f.evaluate().isEmpty) break;
      await t.tap(f.first, warnIfMissed: false);
      await rig.settle(30);
      await snap(t, rig, 'd3_after_continue_$i');
    }
  });
}
