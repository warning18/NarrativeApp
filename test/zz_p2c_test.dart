import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/screens/tower/tower_start_screen.dart';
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

  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
  });
  tearDown(() => p551StartDoll = null);

  for (final (name, label, prefs) in [
    ('g1_start_new', 'Human Kindler\nChange', <String, Object>{}),
    ('g2_start_back', 'Human Kindler\nChange', <String, Object>{'tower_marks_v1': jsonEncode({'bestFloor': 7, 'marks': 40})}),
    ('g3_start_run', 'Human Kindler\nFloor 6', runPrefs152(climb152(7, calling: 'cleric').copyWith(floor: 6))),
  ]) {
    testWidgets(name, (t) async {
      await t.runAsync(loadAppFonts);
      p551StartDoll = 'assets/visuals/heroes/doll/human_cleric_south.png';
      p551HeroLabel = label;
      final rig = Rig152(t, out, AppLanguage.en);
      await rig.boot(prefs, size: const Size(384, 832));
      await rig.tapKey('menu_tower');
      await rig.settle(10);
      await snap(t, rig, name);
    });
  }
}
