// Words and buttons above the weather (the user's rule, #1842 b): the pieces
// that have their own ground (a card, a panel, a button, a tag) say where they
// stand; the two full-screen weather layers (the snow, the sky) are cut round
// them, so rain and snow fall on the art and in the gaps and never on a piece.
// Text lying straight on the art registers nothing: no rectangular hole is
// ever cut in bare art.
//
// The rects are read live, as the layer paints (each registered box's own
// transform to the screen), so a scrolled or moving piece never leaves a stale
// hole.
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// Whether the weather is cut round the pieces (the tests turn it off to
/// compare).
bool weatherHolesOn = true;

/// The most rects cut from one layer: past it the smallest pieces are left
/// under the weather.
const int weatherHolesMax = 16;

final Set<RenderBox> _pieces = {};

/// Marks [child] as a piece with its own ground: no weather over it.
class NoWeather extends SingleChildRenderObjectWidget {
  const NoWeather({super.key, super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderNoWeather();
}

class _RenderNoWeather extends RenderProxyBox {
  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _pieces.add(this);
  }

  @override
  void detach() {
    _pieces.remove(this);
    super.detach();
  }
}

/// [child] (a weather layer) cut round the registered pieces.
class WeatherBehindPieces extends SingleChildRenderObjectWidget {
  const WeatherBehindPieces({super.key, super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderBehindPieces();
}

class _RenderBehindPieces extends RenderProxyBox {
  @override
  void paint(PaintingContext context, Offset offset) {
    final child = this.child;
    if (child == null) return;
    if (!weatherHolesOn || _pieces.isEmpty) {
      context.paintChild(child, offset);
      return;
    }
    final here = getTransformTo(null);
    final inverse = Matrix4.tryInvert(here);
    final bounds = offset & size;
    final holes = <Rect>[];
    if (inverse != null) {
      for (final box in _pieces) {
        if (!box.attached || !box.hasSize || box.size.isEmpty) continue;
        // Not painted this frame (offstage, behind another route): no hole.
        if (!_visible(box)) continue;
        final r = MatrixUtils.transformRect(
          box.getTransformTo(this),
          Offset.zero & box.size,
        );
        final cut = r.shift(offset).intersect(bounds);
        if (cut.width >= 2 && cut.height >= 2) holes.add(cut);
      }
    }
    // The biggest [weatherHolesMax] only: the clip stays cheap.
    holes.sort((a, b) => (b.width * b.height).compareTo(a.width * a.height));
    // A piece inside another is already cut.
    final keep = <Rect>[
      for (final h in holes)
        if (!holes.any(
          (o) =>
              !identical(o, h) &&
              o.contains(h.topLeft) &&
              o.contains(h.bottomRight) &&
              (o != h || holes.indexOf(o) < holes.indexOf(h)),
        ))
          h,
    ];
    if (keep.length > weatherHolesMax) {
      keep.removeRange(weatherHolesMax, keep.length);
    }
    if (keep.isEmpty) {
      context.paintChild(child, offset);
      return;
    }
    final path = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(bounds);
    for (final h in keep) {
      path.addRect(h);
    }
    context.pushClipPath(needsCompositing, offset, bounds, path, (c, o) {
      c.paintChild(child, o);
    }, clipBehavior: Clip.hardEdge);
  }

  /// Whether [box] is on a route that is painted now.
  bool _visible(RenderBox box) {
    for (RenderObject? p = box; p != null; p = p.parent) {
      if (p is RenderOffstage && p.offstage) return false;
    }
    return true;
  }
}
