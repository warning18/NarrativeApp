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
  // The cut of the last paint: a page at rest paints the same rects frame
  // after frame, so the path is made once.
  List<Rect>? _lastKeep;
  Rect? _lastBounds;
  late Path _lastPath;

  @override
  void paint(PaintingContext context, Offset offset) {
    final child = this.child;
    if (child == null) return;
    if (!weatherHolesOn || _pieces.isEmpty) {
      context.paintChild(child, offset);
      return;
    }
    final bounds = offset & size;
    final holes = <Rect>[];
    for (final box in _pieces) {
      final r = _seen(box);
      if (r == null) continue;
      final cut = r.shift(offset).intersect(bounds);
      if (cut.width >= 2 && cut.height >= 2) holes.add(cut);
    }
    // The biggest first; a piece lying wholly on another is already cut (the
    // edges count: the same size, or sharing the right or bottom edge).
    holes.sort((a, b) => (b.width * b.height).compareTo(a.width * a.height));
    final keep = <Rect>[];
    for (final h in holes) {
      if (keep.any(
        (o) =>
            o.left <= h.left &&
            o.top <= h.top &&
            o.right >= h.right &&
            o.bottom >= h.bottom,
      )) {
        continue;
      }
      if (keep.length < weatherHolesMax) keep.add(h);
    }
    if (keep.isEmpty) {
      context.paintChild(child, offset);
      return;
    }
    final same = _lastBounds == bounds &&
        _lastKeep != null &&
        _lastKeep!.length == keep.length &&
        [for (var i = 0; i < keep.length; i++) _lastKeep![i] == keep[i]]
            .every((e) => e);
    if (!same) {
      // The weather is the page less the union of the pieces: overlapping
      // pieces stay cut (an even-odd fill would give the weather back there).
      final union = Path();
      for (final h in keep) {
        union.addRect(h);
      }
      _lastPath = Path.combine(
        PathOperation.difference,
        Path()..addRect(bounds),
        union,
      );
      _lastKeep = keep;
      _lastBounds = bounds;
    }
    context.pushClipPath(needsCompositing, offset, bounds, _lastPath, (c, o) {
      c.paintChild(child, o);
    }, clipBehavior: Clip.hardEdge);
  }

  /// What [box] shows, in this layer's own coordinates: its rect within every
  /// clip above it; null when it is not painted (offstage), faded away or
  /// clipped out (scrolled out of its list).
  Rect? _seen(RenderBox box) {
    if (!box.attached || !box.hasSize || box.size.isEmpty) return null;
    var rect = MatrixUtils.transformRect(
      box.getTransformTo(this),
      Offset.zero & box.size,
    );
    var alpha = 1.0;
    RenderObject child = box;
    for (RenderObject? p = box.parent; p != null; p = p.parent) {
      if (p is RenderOffstage && p.offstage) return null;
      // A route under an opaque one is not painted (the Overlay's theatre
      // leaves its first skipCount entries out).
      if ('${p.runtimeType}' == '_RenderTheater' &&
          p is ContainerRenderObjectMixin<RenderBox, StackParentData> &&
          _skipped(p, child)) {
        return null;
      }
      if (p is RenderOpacity) alpha *= p.opacity;
      if (p is RenderAnimatedOpacity) alpha *= p.opacity.value;
      final c = p.describeApproximatePaintClip(child);
      if (c != null) {
        rect = rect.intersect(
          MatrixUtils.transformRect(p.getTransformTo(this), c),
        );
      }
      child = p;
    }
    if (alpha < 0.05 || rect.width <= 0 || rect.height <= 0) return null;
    return rect;
  }

  /// Whether [entry] is one of the theatre's first skipCount children.
  bool _skipped(
    ContainerRenderObjectMixin<RenderBox, StackParentData> theatre,
    RenderObject entry,
  ) {
    var skip = 0;
    try {
      skip = (theatre as dynamic).skipCount as int;
    } catch (_) {}
    var i = 0;
    for (RenderBox? c = theatre.firstChild;
        c != null;
        c = theatre.childAfter(c)) {
      if (identical(c, entry)) return i < skip;
      i++;
    }
    return false;
  }
}
