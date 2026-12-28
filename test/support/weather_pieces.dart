// QA: where the pieces with their own ground (NoWeather) are seen on the
// screen. The user's rule (December 2026, #1842 b): no weather falls on them.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/widgets/weather_holes.dart';

import 'weather_layers.dart' show PaintWalk;

/// Every piece on the screen now, by what is seen of it.
List<Rect> seenPieces(WidgetTester tester, PaintWalk walk) => [
      for (final e in find.byType(NoWeather, skipOffstage: false).evaluate())
        if (_seen(e.renderObject! as RenderBox, walk) case final r?) r,
    ];

/// What [box] shows on the screen: its rect within every clip above it; null
/// when it is not painted, faded away or clipped out.
Rect? _seen(RenderBox box, PaintWalk walk) {
  if (!walk.painted(box) || !box.hasSize || box.size.isEmpty) return null;
  var rect = MatrixUtils.transformRect(
      box.getTransformTo(null), Offset.zero & box.size);
  RenderObject child = box;
  for (var p = box.parent; p != null; p = p.parent) {
    final c = p.describeApproximatePaintClip(child);
    if (c != null) {
      rect =
          rect.intersect(MatrixUtils.transformRect(p.getTransformTo(null), c));
    }
    child = p;
  }
  return rect.width <= 0 || rect.height <= 0 ? null : rect;
}
