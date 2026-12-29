// Whether a fight's figures are really painted: the picture of the page is
// compared, pixel by pixel, with the sprite each figure should show, so a
// sprite that never loaded, or one hidden under a plate, the strip or the
// page's edge, is told from one the player sees. (A figure's box is there
// before its sprite is: a check of the boxes alone passes on an empty scene.)
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

/// The painter of the figure under [key], once its sprite is loaded: a still
/// one's, or the hero's who breathes (2.10.558, [HeroBreathLayer]; the tests
/// hold his first frame, which is the still).
CustomPaint? _figureOf(WidgetTester tester, String key) {
  final f = find.descendant(
      of: find.byKey(Key(key)),
      matching: find.byWidgetPredicate((w) =>
          w is CustomPaint &&
          const {'_SceneFigurePainter', '_BreathPainter'}
              .contains(w.painter.runtimeType.toString())));
  return f.evaluate().isEmpty ? null : tester.widget<CustomPaint>(f.first);
}

/// Waits until every figure of [keys] has its sprite; false when one never
/// gets it.
Future<bool> figuresLoaded(WidgetTester tester, List<String> keys,
    {int rounds = 60}) async {
  bool all() => keys.every((k) => _figureOf(tester, k) != null);
  for (var i = 0; i < rounds && !all(); i++) {
    await tester
        .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump(const Duration(milliseconds: 50));
  }
  return all();
}

/// The share (0 to 1) of each figure's own pixels that the page shows, by key;
/// 0 for a figure whose sprite is not loaded.
Future<Map<String, double>> figuresPainted(
    WidgetTester tester, GlobalKey boundary, List<String> keys) async {
  final object =
      boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final origin = object.localToGlobal(Offset.zero);
  final out = <String, double>{};
  await tester.runAsync(() async {
    final page = await object.toImage(pixelRatio: 2);
    final seen = (await page.toByteData(format: ui.ImageByteFormat.rawRgba))!;
    for (final key in keys) {
      final paint = _figureOf(tester, key);
      if (paint == null) {
        out[key] = 0;
        continue;
      }
      final painter = paint.painter! as dynamic;
      final frame = painter.runtimeType.toString() == '_BreathPainter'
          ? painter.still
          : painter.frame;
      final image = frame.image as ui.Image;
      final box = frame.box as Rect;
      final sprite = (await image.toByteData())!;
      final rect = tester.getRect(find.byWidget(paint)).shift(-origin);
      final kx = rect.width / box.width, ky = rect.height / box.height;
      var all = 0, shown = 0;
      for (var y = box.top.toInt(); y < box.bottom; y++) {
        for (var x = box.left.toInt(); x < box.right; x++) {
          final at = (y * image.width + x) * 4;
          if (sprite.getUint8(at + 3) < 250) continue;
          all++;
          final px = ((rect.left + (x + .5 - box.left) * kx) * 2).floor();
          final py = ((rect.top + (y + .5 - box.top) * ky) * 2).floor();
          if (px < 0 || py < 0 || px >= page.width || py >= page.height) {
            continue;
          }
          final to = (py * page.width + px) * 4;
          var far = 0;
          for (var c = 0; c < 3; c++) {
            final d = (sprite.getUint8(at + c) - seen.getUint8(to + c)).abs();
            if (d > far) far = d;
          }
          if (far <= 24) shown++;
        }
      }
      out[key] = all == 0 ? 0 : shown / all;
    }
  });
  return out;
}
