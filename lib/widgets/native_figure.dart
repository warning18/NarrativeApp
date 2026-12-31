// Figures drawn from their native sprite (the user's yes of 31 December
// 2026, "version B"): a people whose drawing is larger than the human's is
// never shrunk in a file; the game draws its full drawing at a display scale
// of its own (the goblin's 47 px at the height of 38 beside the human's 43,
// art/handoff/warriors-stills/SIZES.md), nearest-neighbour, its origin on a
// whole device pixel so the pixels stay put. Every other figure is drawn as
// before: this only answers for the figures listed here.
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import 'hero_anim.dart' show heroAnimOn;

/// One people's native drawing and how the game shows it.
@immutable
class NativeHeroFigure {
  const NativeHeroFigure({
    required this.prefix,
    required this.directions,
    required this.scale,
    required this.width,
    required this.height,
    required this.feetRow,
    required this.headRow,
    required this.halfWidth,
    this.strips = const {},
    this.sitEast,
  });

  /// Seated by the fire, facing the fire (east): Art's still; null: the
  /// standing side view stands there.
  final String? sitEast;

  /// The first row of the head (a portrait shows the face where the doll's
  /// was).
  final int headRow;

  /// Art's frames by direction (a breath, an idle): played in place of the
  /// still where there is one; the still where there is none.
  final Map<String, NativeStrip> strips;

  /// The files, `<prefix>_<direction>.png` (heroDollDirections' names).
  final String prefix;

  /// The directions drawn, in the doll's ring order (the front first).
  final List<String> directions;

  /// Display pixels per native pixel, beside the human's 43 (SIZES.md).
  final double scale;

  /// The canvas, in native pixels.
  final int width, height;

  /// The row under the feet (the same in every direction).
  final int feetRow;

  /// How far the figure reaches either side of its middle, in display
  /// pixels (the hero's plate starts after it).
  final double halfWidth;

  String asset(String direction) => '${prefix}_$direction.png';

  /// The direction a turn of [step] steps shows: the drawn ones in turn
  /// (front, side, back... when the people has no diagonals).
  String turn(int step) => directions[step % directions.length];
}

/// A strip of native frames side by side (any count, each the canvas's
/// size, the feet on the same row), each shown for its own time.
@immutable
class NativeStrip {
  const NativeStrip(this.asset, {required this.frames, required this.times});

  final String asset;
  final int frames;

  /// Milliseconds per frame: one for every frame, or one per frame.
  final List<int> times;

  int _time(int i) => times.length == 1 ? times.first : times[i % times.length];

  /// The frame shown [ms] milliseconds into the loop.
  int frameAt(int ms) {
    var total = 0;
    for (var i = 0; i < frames; i++) {
      total += _time(i);
    }
    if (total <= 0) return 0;
    var t = ms % total;
    for (var i = 0; i < frames; i++) {
      t -= _time(i);
      if (t < 0) return i;
    }
    return frames - 1;
  }
}

/// The Carver goblin (Art's goblin8/native64: 47 px tall, feet on row 53),
/// at the height of 38.
const NativeHeroFigure goblinCarverFigure = NativeHeroFigure(
  prefix: 'assets/visuals/heroes/native/goblin_warrior',
  directions: [
    'south',
    'south_east',
    'east',
    'north_east',
    'north',
    'north_west',
    'west',
    'south_west',
  ],
  scale: 38 / 47,
  width: 64,
  height: 64,
  feetRow: 54,
  headRow: 7,
  halfWidth: 13,
  sitEast: 'assets/visuals/heroes/native/goblin_warrior_sit_east.png',
);

/// The Carver Naga (Art's finished 8 views, 56 px tall, feet on row 61),
/// at the height of 50.
const NativeHeroFigure nagaCarverFigure = NativeHeroFigure(
  prefix: 'assets/visuals/heroes/native/naga_warrior',
  directions: [
    'south',
    'south_east',
    'east',
    'north_east',
    'north',
    'north_west',
    'west',
    'south_west',
  ],
  scale: 50 / 56,
  width: 64,
  height: 64,
  feetRow: 62,
  headRow: 6,
  halfWidth: 16,
);

/// The Carver troll (Art's finished 8 views, 53 px tall and a knot of
/// hair, feet on row 61), at its own size.
const NativeHeroFigure trollCarverFigure = NativeHeroFigure(
  prefix: 'assets/visuals/heroes/native/troll_warrior',
  directions: [
    'south',
    'south_east',
    'east',
    'north_east',
    'north',
    'north_west',
    'west',
    'south_west',
  ],
  scale: 1,
  width: 64,
  height: 64,
  feetRow: 62,
  headRow: 6,
  halfWidth: 16,
);

/// Pictures and tests: the native figures without the Tower's switch.
bool nativeHeroFiguresForTests = false;

/// The native figure of [race] with [calling], or null (drawn as before).
/// [peoples]: a Tower or Descent climb under the peoples' rules (rules 39);
/// the story never draws one.
NativeHeroFigure? nativeHeroFigureOf(String race, String? calling,
    {required bool peoples}) {
  if (!peoples && !nativeHeroFiguresForTests) return null;
  if (calling != 'warrior') return null;
  return switch (race) {
    'dwarf' => goblinCarverFigure,
    'elf' => nagaCarverFigure,
    'orc' => trollCarverFigure,
    _ => null,
  };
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
      this.opacity = 1,
      this.roomAbove = true,
      this.byHead = false});

  final NativeHeroFigure figure;
  final String direction;
  final double side;
  final double opacity;

  /// A drawing taller than the doll's square: the box grows upward to hold
  /// it (nothing above it is covered); false where the square is fixed (a
  /// tile, a round portrait).
  final bool roomAbove;

  /// A portrait: the head where the doll's head was (row 3), not the feet.
  final bool byHead;

  /// How far [figure]'s head reaches above the doll's square of [side]
  /// (0: it fits), at its display scale, its feet on the doll's feet row.
  static double headAbove(NativeHeroFigure figure, double side) {
    final k = side / 48;
    final s = k * figure.scale;
    return math.max(0, (figure.feetRow - figure.headRow) * s - dollFeetRow * k);
  }

  @override
  Widget build(BuildContext context) {
    final k = side / 48;
    final s = k * figure.scale;
    final w = figure.width * s, h = figure.height * s;
    final top = byHead
        ? 3 * k - figure.headRow * s
        : dollFeetRow * k - figure.feetRow * s;
    final above = roomAbove ? headAbove(figure, side) : 0.0;
    return SizedBox(
        width: side,
        height: side + above,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(
              left: (side - w) / 2,
              top: top + above,
              width: w,
              height: h,
              child: PixelSnap(
                  child: NativeFrames(
                      figure: figure,
                      direction: direction,
                      width: w,
                      height: h,
                      still: Image.asset(figure.asset(direction),
                          key: Key('native_hero_$direction'),
                          width: w,
                          height: h,
                          fit: BoxFit.fill,
                          opacity: opacity == 1
                              ? null
                              : AlwaysStoppedAnimation(opacity),
                          filterQuality: FilterQuality.none,
                          isAntiAlias: false)))),
        ]));
  }
}

final Map<String, Future<ui.Image?>> _strips = {};

Future<ui.Image?> _loadStrip(String asset) =>
    _strips.putIfAbsent(asset, () async {
      try {
        final data = await rootBundle.load(asset);
        final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
        return (await codec.getNextFrame()).image;
      } catch (_) {
        return null;
      }
    });

/// [figure]'s frames facing [direction] played in a box of [width] x
/// [height] (the canvas at its display scale), nearest-neighbour; [still]
/// while they load, when there are none, under Reduce Motion, or with the
/// heroes' animation off.
class NativeFrames extends StatefulWidget {
  const NativeFrames(
      {super.key,
      required this.figure,
      required this.direction,
      required this.width,
      required this.height,
      required this.still,
      this.wrap});

  final NativeHeroFigure figure;
  final String direction;
  final double width, height;
  final Widget still;

  /// Where the frames stand (the still's place may differ): around them.
  final Widget Function(Widget frames)? wrap;

  @override
  State<NativeFrames> createState() => _NativeFramesState();
}

class _NativeFramesState extends State<NativeFrames>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker((d) {
    final strip = widget.figure.strips[widget.direction];
    if (strip == null) return;
    final f = strip.frameAt(d.inMilliseconds);
    if (f != _frame) setState(() => _frame = f);
  });
  ui.Image? _image;
  int _frame = 0;
  String? _asset;

  void _load() {
    final strip = widget.figure.strips[widget.direction];
    if (strip == null || strip.asset == _asset) return;
    _asset = strip.asset;
    _image = null;
    _loadStrip(strip.asset).then((img) {
      if (!mounted || _asset != strip.asset) return;
      setState(() => _image = img);
      if (img != null && !_ticker.isActive) _ticker.start();
    });
  }

  @override
  void initState() {
    super.initState();
    if (heroAnimOn) _load();
  }

  @override
  void didUpdateWidget(NativeFrames old) {
    super.didUpdateWidget(old);
    if (heroAnimOn) _load();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strip = widget.figure.strips[widget.direction];
    final image = _image;
    if (strip == null ||
        image == null ||
        !heroAnimOn ||
        MediaQuery.of(context).disableAnimations) {
      return widget.still;
    }
    return SizedBox(
        key: Key('native_frames_${widget.direction}'),
        width: widget.width,
        height: widget.height,
        child: CustomPaint(
            painter:
                _FramePainter(image, strip.frames, _frame % strip.frames)));
  }
}

class _FramePainter extends CustomPainter {
  _FramePainter(this.image, this.frames, this.frame);

  final ui.Image image;
  final int frames, frame;

  @override
  void paint(Canvas canvas, Size size) {
    final fw = image.width / frames;
    canvas.drawImageRect(
        image,
        Rect.fromLTWH(fw * frame, 0, fw, image.height.toDouble()),
        Offset.zero & size,
        Paint()
          ..filterQuality = FilterQuality.none
          ..isAntiAlias = false);
  }

  @override
  bool shouldRepaint(_FramePainter old) =>
      old.image != image || old.frame != frame;
}

/// [figure] standing, facing [direction], at [k] display px per art pixel
/// (the page's scale): the canvas's width, its feet on the box's bottom (the
/// rows under the feet hang below it). Its frames where Art made some,
/// else [still].
class NativeHeroStand extends StatelessWidget {
  const NativeHeroStand(
      {super.key,
      required this.figure,
      required this.direction,
      required this.k,
      required this.still});

  final NativeHeroFigure figure;
  final String direction;
  final double k;
  final Widget still;

  @override
  Widget build(BuildContext context) {
    if (!figure.strips.containsKey(direction)) return still;
    final s = k * figure.scale;
    final w = figure.width * s, h = figure.height * s;
    return NativeFrames(
        figure: figure,
        direction: direction,
        width: w,
        height: h,
        still: still,
        wrap: (frames) => SizedBox(
            width: w,
            height: figure.feetRow * s,
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned(left: 0, top: 0, width: w, height: h, child: frames),
            ])));
  }
}

/// The hero's native figure on the screens below (the Tower's floor and a
/// Tower or Descent fight under the peoples' rules): the bands, the heads
/// and the fire read it; the story never sets one.
class NativeHeroScope extends InheritedWidget {
  const NativeHeroScope(
      {super.key, required this.figure, required super.child});

  final NativeHeroFigure? figure;

  static NativeHeroFigure? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<NativeHeroScope>()?.figure;

  @override
  bool updateShouldNotify(NativeHeroScope old) => old.figure != figure;
}

final Map<String, Future<(ui.Image, Rect)?>> _heads = {};

/// [figure]'s head, cut from its side view (east): a square as wide as the
/// figure, from the top of its head, as the other heroes' heads are cut.
Future<(ui.Image, Rect)?> _headOf(NativeHeroFigure figure) =>
    _heads.putIfAbsent(figure.prefix, () async {
      final image = await _loadStrip(figure.asset('east'));
      if (image == null) return null;
      final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      if (data == null) return null;
      var minX = image.width, minY = image.height, maxX = -1;
      for (var y = 0; y < image.height; y++) {
        for (var x = 0; x < image.width; x++) {
          if (data.getUint8((y * image.width + x) * 4 + 3) > 8) {
            minX = math.min(minX, x);
            maxX = math.max(maxX, x);
            minY = math.min(minY, y);
          }
        }
      }
      if (maxX < 0) return null;
      final side = (maxX - minX + 1).toDouble();
      final cx = (minX + maxX + 1) / 2;
      return (image, Rect.fromLTWH(cx - side / 2, minY - 1.0, side, side));
    });

/// [figure]'s head in a square, nearest-neighbour ([fallback] while it
/// loads).
class NativeHeroHead extends StatelessWidget {
  const NativeHeroHead(
      {super.key, required this.figure, required this.fallback});

  final NativeHeroFigure figure;
  final Widget fallback;

  @override
  Widget build(BuildContext context) => FutureBuilder<(ui.Image, Rect)?>(
      future: _headOf(figure),
      builder: (context, snap) {
        final got = snap.data;
        if (got == null) return fallback;
        return CustomPaint(
            key: const Key('native_hero_head'),
            painter: _HeadCut(got.$1, got.$2));
      });
}

class _HeadCut extends CustomPainter {
  _HeadCut(this.image, this.rect);

  final ui.Image image;
  final Rect rect;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawImageRect(
      image,
      rect,
      Offset.zero & size,
      Paint()
        ..filterQuality = FilterQuality.none
        ..isAntiAlias = false);

  @override
  bool shouldRepaint(_HeadCut old) => old.image != image || old.rect != rect;
}
