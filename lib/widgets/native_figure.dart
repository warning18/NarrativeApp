// Figures drawn from their native sprite (the user's yes of 31 December
// 2026, "version B"): a people whose drawing is larger than the human's is
// never shrunk in a file; the game draws its full drawing at a display scale
// of its own (the goblin's 47 px at the height of 38 beside the human's 43,
// art/handoff/warriors-stills/SIZES.md), nearest-neighbour, its origin on a
// whole device pixel so the pixels stay put. Every other figure is drawn as
// before: this only answers for the figures listed here.
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// One people's native drawing and how the game shows it.
@immutable
class NativeHeroFigure {
  const NativeHeroFigure({
    required this.prefix,
    required this.scale,
    required this.canvas,
    required this.feetRow,
    required this.halfWidth,
  });

  /// The files, `<prefix>_<direction>.png` (heroDollDirections' names).
  final String prefix;

  /// Display pixels per native pixel, beside the human (38 / 47).
  final double scale;

  /// The canvas's side, in native pixels.
  final int canvas;

  /// The row under the feet (the same in every direction).
  final int feetRow;

  /// How far the figure reaches either side of its middle, in display
  /// pixels (the hero's plate starts after it).
  final double halfWidth;

  String asset(String direction) => '${prefix}_$direction.png';
}

/// The Carver goblin (Art's goblin8/native64: 47 px tall, feet on row 53).
const NativeHeroFigure goblinCarverFigure = NativeHeroFigure(
  prefix: 'assets/visuals/heroes/native/goblin_warrior',
  scale: 38 / 47,
  canvas: 64,
  feetRow: 54,
  halfWidth: 13,
);

/// Pictures and tests: the native figures without the Tower's switch.
bool nativeHeroFiguresForTests = false;

/// The native figure of [race] with [calling], or null (drawn as before).
/// [peoples]: a Tower or Descent climb under the peoples' rules (rules 39);
/// the story never draws one.
NativeHeroFigure? nativeHeroFigureOf(String race, String? calling,
    {required bool peoples}) {
  if (!peoples && !nativeHeroFiguresForTests) return null;
  if (race == 'dwarf' && calling == 'warrior') return goblinCarverFigure;
  return null;
}

/// The row under the feet of the 48 x 48 doll files (the dwarf's): a native
/// figure stands where the doll's figure stood.
const int dollFeetRow = 46;

/// Paints its child with its origin on a whole device pixel: a figure drawn
/// at a display scale that is not a whole number keeps the same pixels from
/// frame to frame, wherever the page puts it.
class PixelSnap extends SingleChildRenderObjectWidget {
  const PixelSnap({super.key, super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      RenderPixelSnap(MediaQuery.devicePixelRatioOf(context));

  @override
  void updateRenderObject(BuildContext context, RenderPixelSnap renderObject) =>
      renderObject.ratio = MediaQuery.devicePixelRatioOf(context);
}

class RenderPixelSnap extends RenderProxyBox {
  RenderPixelSnap(this._ratio);

  double _ratio;
  set ratio(double v) {
    if (v == _ratio) return;
    _ratio = v;
    markNeedsPaint();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final child = this.child;
    if (child == null) return;
    double snap(double v) => (v * _ratio).roundToDouble() / _ratio;
    context.paintChild(child, Offset(snap(offset.dx), snap(offset.dy)));
  }
}

/// [figure] facing [direction] in the square a 48 x 48 doll file drawn at
/// [side] (BoxFit.contain) would fill: the same middle, the feet on the
/// doll's feet row, at the figure's display scale. It may reach past the
/// square (a native drawing is larger): nothing clips it.
class NativeHeroPicture extends StatelessWidget {
  const NativeHeroPicture(
      {super.key,
      required this.figure,
      required this.direction,
      required this.side,
      this.opacity = 1});

  final NativeHeroFigure figure;
  final String direction;
  final double side;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    final k = side / 48;
    final s = k * figure.scale;
    final w = figure.canvas * s;
    return SizedBox(
        width: side,
        height: side,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(
              left: (side - w) / 2,
              top: dollFeetRow * k - figure.feetRow * s,
              width: w,
              height: w,
              child: PixelSnap(
                  child: Image.asset(figure.asset(direction),
                      key: Key('native_hero_$direction'),
                      width: w,
                      height: w,
                      fit: BoxFit.fill,
                      opacity:
                          opacity == 1 ? null : AlwaysStoppedAnimation(opacity),
                      filterQuality: FilterQuality.none,
                      isAntiAlias: false))),
        ]));
  }
}
