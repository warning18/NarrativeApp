// QA: what the weather really paints over a screen's controls, for
// test/qa_tower_weather_layer_test.dart (the user's bug of 5 December 2026:
// the fog's squares drawn over the Tower's buttons). Test-only: it reads the
// render tree and the weather's own painters; it never edits lib/.
//
// Three signals, none tied to how the weather is built:
//
// 1. Paint order. The render tree is walked depth first in paint order (a
//    parent, then its children as visitChildren gives them: the order a
//    Stack, a Flex and the Overlay's theatre paint in; what is not painted is
//    left out: an offstage box, a zero opacity, the routes the theatre skips,
//    the hidden children of an IndexedStack). Every render object gets the
//    step it is entered at and the step it is left at: a painter paints at
//    the first, a foreground painter at the second.
// 2. The weather's painters. A weather layer is a RenderCustomPaint whose
//    painter is one of the weather's (by the words of its class name: Sky,
//    Storm, Drift, Snow, Flakes, Fog, Mist, Rain, Ash, Dust..., see
//    [isWeatherPainter]), or one under a key the test names. It is wide when
//    its box spans the screen (a layer over everything), a piece's own
//    otherwise (a button's, a panel's, a tab's).
// 3. Its ink. For each control, the pieces' painters that paint after any
//    painted piece of it are drawn alone, by their own paint(), where they
//    stand on the screen, clipped to the control's face; whatever a control
//    paints after them (a plate by its own paint, a text or a picture as its
//    box) wipes what it covers; and the pixels of weather left on the
//    control's own body are counted. So a painter under the button's plate
//    is behind it, and a cap resting on a top edge is no fault (the face is
//    the control's box less a rim of [weatherRim] px, and a piece's painter
//    is judged inside the piece's box, less that rim). The wide layers are
//    drawn alone too, at the strength they have, as one picture of the
//    screen ([WeatherLook.wash]): what they change is the test's to cap.
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

/// The rim of a control the weather may rest on (a cap of snow, dust or ash
/// sits on the top edge, 2 px into the box).
const double weatherRim = 3;

/// The least alpha (of 255) of a pixel that counts as weather ink, and the
/// least number of such pixels on a control's face that counts as painted
/// over (the smallest flake is one pixel; four is no rounding error).
const int weatherInkAlpha = 8;
const int weatherInkPixels = 4;

/// The least alpha (of 255) of a pixel over a text that counts as covering
/// it, and the least number of such pixels: a text takes no weather or
/// accent at all, beyond the fringe of an anti-aliased edge.
const int weatherTextAlpha = 64;
const int weatherTextPixels = 2;

/// The least alpha (of 255) of a control's own body under a pixel of weather
/// for that pixel to be over the control (its box may be wider than what it
/// paints: a panel's ragged frame, the gaps of a card).
const int weatherBodyAlpha = 64;

/// The tallest keyed widget that is a pill (a chip, a tag, a label) when it
/// takes no tap.
const double weatherPillHeight = 44;

/// How far a weather painter draws outside its own box (a cap above the top
/// edge, the drips under it, the puff of a knock).
const double _reach = 40;

const Set<String> _weatherWords = {
  'sky', 'storm', 'sandstorm', 'drift', 'snow', 'snowfall', 'flake', //
  'flakes', 'fog', 'mist', 'haze', 'veil', 'rain', 'drizzle', 'ash', 'dust',
  'sand', 'weather', 'hail', 'cloud', 'clouds',
};

/// Whether [painter] is one of the weather's, by the words of its class name
/// (InkSkyPainter, _StormPainter, _DriftPainter, _SnowPainter,
/// _FlakesPainter...).
bool isWeatherPainter(CustomPainter? painter) => _named(painter, _weatherWords);

/// The words of a season accent's painter: the leaves and petals that fall
/// (InkSeasonPainter), those that rest on a piece and the frost
/// (_SettlePainter), the Heat's sparks (_EmberPainter).
const Set<String> _accentWords = {
  'season', 'seasons', 'settle', 'settled', 'ember', 'embers', 'leaf', //
  'leaves', 'petal', 'petals', 'blossom', 'frost', 'spark', 'sparks',
};

/// Whether [painter] is a season accent's, by the words of its class name.
bool isSeasonPainter(CustomPainter? painter) => _named(painter, _accentWords);

/// The test of the look under way: which painters are its layers (the
/// weather's, unless [lookAtWeather] is told another).
bool Function(CustomPainter? painter) _isLayer = isWeatherPainter;

bool _named(CustomPainter? painter, Set<String> names) {
  if (painter == null) return false;
  final words = RegExp('[A-Z][a-z0-9]*|[a-z0-9]+')
      .allMatches('${painter.runtimeType}')
      .map((m) => m[0]!.toLowerCase());
  return words.any(names.contains);
}

/// The render tree in paint order.
class PaintWalk {
  PaintWalk(RenderObject root) {
    _walk(root);
  }

  final Map<RenderObject, int> enter = {};
  final Map<RenderObject, int> exit = {};
  final List<RenderObject> order = [];
  int _tick = 0;

  bool painted(RenderObject o) => enter.containsKey(o);

  void _walk(RenderObject o) {
    enter[o] = _tick++;
    order.add(o);
    for (final c in _paintedChildren(o)) {
      _walk(c);
    }
    exit[o] = _tick++;
  }

  static List<RenderObject> _paintedChildren(RenderObject o) {
    if (o is RenderOffstage && o.offstage) return const [];
    if (o is RenderOpacity && o.opacity == 0) return const [];
    if (o is RenderAnimatedOpacity && o.opacity.value == 0) return const [];
    final kids = <RenderObject>[];
    o.visitChildren(kids.add);
    if (o is RenderIndexedStack) {
      final i = o.index;
      return i == null || i < 0 || i >= kids.length ? const [] : [kids[i]];
    }
    if ('${o.runtimeType}' == '_RenderTheater' &&
        o is ContainerRenderObjectMixin<RenderBox, StackParentData>) {
      // The Overlay's theatre does not paint its first skipCount entries (the
      // routes under an opaque one), nor what they sent to the overlay.
      var skip = 0;
      try {
        skip = (o as dynamic).skipCount as int;
      } catch (_) {}
      final entries = <RenderObject>{};
      for (RenderBox? c = o.firstChild; c != null; c = o.childAfter(c)) {
        entries.add(c);
      }
      final out = <RenderObject>[];
      var seen = 0, on = true;
      for (final k in kids) {
        if (entries.contains(k)) on = seen++ >= skip;
        if (on) out.add(k);
      }
      return out;
    }
    return kids;
  }
}

Rect? _globalRect(RenderObject o) {
  if (o is! RenderBox || !o.attached || !o.hasSize) return null;
  return MatrixUtils.transformRect(
    o.getTransformTo(null),
    Offset.zero & o.size,
  );
}

/// What can be seen of [o]: the product of the opacities above it and the
/// rect, on the screen, the clips above it leave.
({double alpha, Rect? clip, List<Path> holes}) _sight(RenderObject o) {
  var alpha = 1.0;
  Rect? clip;
  final holes = <Path>[];
  RenderObject child = o;
  var parent = o.parent;
  while (parent != null) {
    if (parent is RenderOpacity) {
      alpha *= parent.opacity;
    } else if (parent is RenderAnimatedOpacity) {
      alpha *= parent.opacity.value;
    } else if (parent is RenderClipPath && parent.clipper != null) {
      // A cut-out (the fight's weather is cut round the dice).
      holes.add(
        parent.clipper!
            .getClip(parent.size)
            .transform(parent.getTransformTo(null).storage),
      );
    }
    final c = parent.describeApproximatePaintClip(child);
    if (c != null) {
      final g = MatrixUtils.transformRect(parent.getTransformTo(null), c);
      clip = clip == null ? g : clip.intersect(g);
    }
    child = parent;
    parent = parent.parent;
  }
  return (alpha: alpha.clamp(0.0, 1.0), clip: clip, holes: holes);
}

bool _within(RenderObject o, RenderObject ancestor) {
  for (RenderObject? p = o; p != null; p = p.parent) {
    if (identical(p, ancestor)) return true;
  }
  return false;
}

/// A weather painter on the screen.
class WeatherLayer {
  WeatherLayer(
    this.box,
    this.painter,
    this.step,
    this.rect,
    this.clip,
    this.holes,
    this.alpha,
    this.wide, [
    this.tag,
  ]);

  final RenderCustomPaint box;
  final CustomPainter painter;

  /// The paint step it paints at.
  final int step;
  final Rect rect;

  /// What the clips above it leave of the screen (null: all of it), and the
  /// cut-outs above it.
  final Rect? clip;
  final List<Path> holes;

  /// The product of the opacities above it (a sky easing in, a lull).
  final double alpha;

  /// A layer over the whole screen (its box spans the screen: the rain, the
  /// snow, a storm, a wisp of fog), not a piece's own painter (its box is a
  /// button's, a panel's, a tab's).
  final bool wide;

  /// The key it was found by, when it is not one of the weather's by name.
  final String? tag;

  /// Whether a piece's painter is judged inside the piece's box only (the
  /// weather's caps); false, wherever it draws (a leaf resting on a button
  /// reaches over what stands above the button).
  bool ownBox = true;

  /// A wide layer that paints after a control at least: over the screen. One
  /// painted before every control is behind it (a mist behind the content).
  bool over = false;

  String get name =>
      tag == null ? '${painter.runtimeType}' : '$tag:${painter.runtimeType}';

  /// Its own paint, where it stands on the screen. At full strength unless
  /// [real], which counts the opacity above it.
  ///
  /// A piece's own painter is drawn inside the piece's box only, less the rim
  /// at its top: what it rests on the top edge or hangs under it (a cap, the
  /// drips) belongs to the edge.
  void paintOn(Canvas canvas, {bool real = false}) {
    canvas.save();
    if (clip != null) canvas.clipRect(clip!);
    for (final hole in holes) {
      canvas.clipPath(hole);
    }
    if (!wide && ownBox) {
      canvas.clipRect(
        Rect.fromLTRB(
          rect.left,
          rect.top + weatherRim,
          rect.right,
          rect.bottom,
        ),
      );
    }
    if (real) {
      canvas.saveLayer(
        null,
        Paint()..color = Color.fromRGBO(0, 0, 0, alpha.clamp(0.0, 1.0)),
      );
    } else {
      canvas.save();
    }
    canvas.transform(box.getTransformTo(null).storage);
    painter.paint(canvas, box.size);
    canvas.restore();
    canvas.restore();
  }
}

/// A control on the screen: a button, a card, a pill.
class WeatherTarget {
  WeatherTarget(this.label, this.box, this.rect, this.face, this.firstPaint);

  String label;
  final RenderBox box;
  final Rect rect;

  /// What can be seen of it, less the rim.
  final Rect face;

  /// The paint step of its first painted piece.
  final int firstPaint;

  /// Its plates: what it is made of that fills (a button's fill, a panel's
  /// paper, a painted frame), each with its paint step and where it lies on
  /// the screen. What the weather painted before a plate, under it, is
  /// hidden by as much as the plate covers.
  final List<(int, RenderBox, Rect)> plates = [];

  /// Its texts and pictures, each with its paint step and its box on the
  /// screen: with the plates, the control's own body. Weather is over the
  /// control where it is over that, and painted after it.
  final List<(int, Rect)> marks = [];

  /// Its texts: each with its paint step, its box on the screen and what it
  /// says.
  final List<(int, RenderParagraph, Rect, String)> texts = [];
}

/// What lies over one text of a control at one instant.
class WeatherTextFinding {
  WeatherTextFinding(this.target, this.text, this.rect);

  final WeatherTarget target;
  final String text;
  final Rect rect;

  /// The pixels of the text's box under a piece's own painter (painted after
  /// the text), and those painters.
  int pieceInk = 0;
  final Set<String> piecePainters = {};

  /// The same under each class of layer over the whole screen.
  final Map<String, int> wideInk = {};
}

/// What the weather does to one control at one instant.
class WeatherFinding {
  WeatherFinding(this.target, this.above, this.ink);

  final WeatherTarget target;

  /// The weather painters stacked above it whose reach meets its face.
  final List<WeatherLayer> above;

  /// The pixels of its face they lay ink on.
  final int ink;

  bool get paintedOver => ink >= weatherInkPixels;

  double get share =>
      (ink / math.max(1.0, target.face.width * target.face.height)).clamp(
        0.0,
        1.0,
      );
}

/// One look at the screen.
class WeatherLook {
  WeatherLook(
    this.layers,
    this.targets,
    this.findings,
    this.screenInk,
    this.near,
    this.wash,
    this.width,
    this.height, {
    this.texts = const [],
    this.inkBy = const {},
  });

  /// What lies over the controls' texts (when the look was asked for it).
  final List<WeatherTextFinding> texts;

  /// The pixels of the whole screen each painter class lays ink on (when the
  /// look was asked for it).
  final Map<String, int> inkBy;

  /// The layers over the whole screen, drawn alone at the strength they have
  /// now: premultiplied RGBA, [width] by [height].
  final Uint8List wash;
  final int width, height;

  final List<WeatherLayer> layers;
  final List<WeatherTarget> targets;
  final List<WeatherFinding> findings;

  /// The pixels of the whole screen the weather's painters lay ink on.
  final int screenInk;

  /// How many controls a weather painter's reach meets, above or below them
  /// (none: nothing was there to judge).
  final int near;
}

bool _paints(RenderObject o) =>
    o is RenderParagraph ||
    o is RenderImage ||
    o is RenderDecoratedBox ||
    o is RenderPhysicalModel ||
    o is RenderPhysicalShape ||
    o is RenderEditable ||
    (o is RenderCustomPaint &&
        ((o.painter != null && !_isLayer(o.painter)) ||
            (o.foregroundPainter != null && !_isLayer(o.foregroundPainter)))) ||
    '${o.runtimeType}'.contains('ColoredBox');

/// The fill of a plain box ([RenderPhysicalModel], a ColoredBox...), or
/// null.
Color? _fillOf(RenderObject o) {
  if (o is RenderPhysicalModel) return o.color;
  if (o is RenderPhysicalShape) return o.color;
  if ('${o.runtimeType}'.contains('ColoredBox')) {
    try {
      return (o as dynamic).color as Color?;
    } catch (_) {
      return null;
    }
  }
  return null;
}

/// Whether [o] is a plate: something of a control that can hide what was
/// painted under it (a fill, a decoration, a painter of its own).
bool _plate(RenderObject o) {
  if (o is RenderDecoratedBox) {
    return o.position == DecorationPosition.background;
  }
  if (o is RenderCustomPaint) {
    return o.painter != null && !_isLayer(o.painter);
  }
  return _fillOf(o) != null;
}

/// Draws the plate [o] on [canvas] by its own paint, where it stands on the
/// screen; with [wipe], takes it out of what is there instead (what the
/// plate covers is hidden by as much as it covers it).
void _drawPlate(Canvas canvas, RenderBox o, {bool wipe = false}) {
  final clip = _sight(o).clip;
  canvas.save();
  if (clip != null) canvas.clipRect(clip);
  canvas.saveLayer(
    null,
    Paint()..blendMode = wipe ? BlendMode.dstOut : BlendMode.srcOver,
  );
  canvas.transform(o.getTransformTo(null).storage);
  if (o is RenderCustomPaint) {
    canvas.save();
    o.painter!.paint(canvas, o.size);
    canvas.restore();
  } else if (o is RenderDecoratedBox) {
    final painter = o.decoration.createBoxPainter(() {});
    painter.paint(canvas, Offset.zero, o.configuration.copyWith(size: o.size));
    painter.dispose();
  } else {
    final fill = _fillOf(o);
    if (fill != null) {
      canvas.drawRect(Offset.zero & o.size, Paint()..color = fill);
    }
  }
  canvas.restore();
  canvas.restore();
}

bool _taps(Widget w) =>
    (w is GestureDetector &&
        (w.onTap != null || w.onTapDown != null || w.onTapUp != null)) ||
    (w is InkResponse && w.onTap != null) ||
    (w is ButtonStyleButton && w.enabled);

double _area(Rect r) => r.width * r.height;

String? _stringKey(Widget w) => switch (w.key) {
  ValueKey<String>(:final value) => value,
  _ => null,
};

/// Whether the keyed [e] is a control: it takes a tap itself, or what takes
/// the tap fills it (inside it), or wraps it closely (around it).
bool _control(Element e, Rect rect) {
  if (_taps(e.widget)) return true;
  var found = false;
  void down(Element c) {
    if (found) return;
    if (_taps(c.widget)) {
      final r = _globalRect(c.renderObject!);
      if (r != null && _area(r) >= 0.6 * _area(rect)) {
        found = true;
        return;
      }
    }
    c.visitChildElements(down);
  }

  e.visitChildElements(down);
  if (found) return true;
  e.visitAncestorElements((a) {
    final ro = a.renderObject;
    final r = ro == null ? null : _globalRect(ro);
    if (r == null) return true;
    if (_area(r) > 1.6 * _area(rect)) return false;
    if (_taps(a.widget)) {
      found = true;
      return false;
    }
    return true;
  });
  return found;
}

/// The controls on the screen: every enabled button; every widget keyed with
/// one of [prefixes] that takes a tap (a card, a pouch, a door) and, with
/// [pills], every small one that takes none (a chip, a tag, a label); and
/// the widgets keyed [cards], whatever their size (a card that only shows).
/// Any other control wider than half the screen's area is a sheet or a page,
/// not a control.
List<WeatherTarget> weatherTargets(
  WidgetTester tester,
  PaintWalk walk, {
  List<String> prefixes = const ['tower_'],
  bool pills = false,
  Set<String> cards = const {},
}) {
  final view =
      Offset.zero & (tester.view.physicalSize / tester.view.devicePixelRatio);
  final byBox = <RenderObject, WeatherTarget>{};
  for (final e in tester.allElements) {
    final w = e.widget;
    final key = _stringKey(w);
    final button = w is ButtonStyleButton && w.enabled;
    final card = key != null && cards.contains(key);
    final keyed = key != null && prefixes.any(key.startsWith);
    if (!button && !keyed && !card) continue;
    final ro = e.renderObject;
    if (ro is! RenderBox || !walk.painted(ro)) continue;
    final rect = _globalRect(ro);
    if (rect == null || rect.isEmpty) continue;
    final pill =
        pills &&
        rect.height <= weatherPillHeight &&
        rect.width <= 0.6 * view.width;
    if (!card) {
      if (_area(rect) > 0.5 * _area(view)) continue;
      if (!button && !pill && !_control(e, rect)) continue;
    }
    final sight = _sight(ro);
    if (sight.alpha < 0.05) continue;
    var seen = rect.intersect(view);
    if (sight.clip != null) seen = seen.intersect(sight.clip!);
    final face = seen.deflate(weatherRim);
    if (face.width < 6 || face.height < 6) continue;
    var label = key ?? '';
    if (label.isEmpty) {
      final texts = <String>[];
      void down(Element c) {
        final cw = c.widget;
        if (cw is Text && cw.data != null) texts.add(cw.data!);
        if (cw is RichText) texts.add(cw.text.toPlainText());
        c.visitChildElements(down);
      }

      e.visitChildElements(down);
      label = '${w.runtimeType} "${texts.toSet().join('/')}"';
    }
    final had = byBox[ro];
    if (had != null) {
      if (!had.label.contains(label)) had.label = '${had.label}+$label';
      continue;
    }
    int? first;
    final plates = <(int, RenderBox, Rect)>[];
    final marks = <(int, Rect)>[];
    final texts = <(int, RenderParagraph, Rect, String)>[];
    for (var i = walk.order.indexOf(ro); i < walk.order.length; i++) {
      final o = walk.order[i];
      if (walk.enter[o]! > walk.exit[ro]!) break;
      if (!_paints(o)) continue;
      first ??= walk.enter[o]!;
      var r = _globalRect(o);
      if (r == null) continue;
      final clip = _sight(o).clip;
      if (clip != null) r = r.intersect(clip);
      if (r.width <= 0 || r.height <= 0) continue;
      if (_plate(o)) {
        plates.add((walk.enter[o]!, o as RenderBox, r));
      } else {
        marks.add((walk.enter[o]!, r));
        if (o is RenderParagraph) {
          final said = o.text.toPlainText().trim();
          if (said.isNotEmpty) texts.add((walk.enter[o]!, o, r, said));
        }
      }
    }
    byBox[ro] = WeatherTarget(label, ro, rect, face, first ?? walk.exit[ro]!)
      ..plates.addAll(plates)
      ..marks.addAll(marks)
      ..texts.addAll(texts);
  }
  return byBox.values.toList();
}

/// The weather's painters on the screen, in paint order: those that are the
/// weather's by name, and every painter under a widget keyed [layerKeys] (a
/// weather layer whose painter is not named for it: the fight's
/// `fight_weather`).
List<WeatherLayer> weatherLayers(
  WidgetTester tester,
  PaintWalk walk, {
  Set<String> layerKeys = const {},
}) {
  final view =
      Offset.zero & (tester.view.physicalSize / tester.view.devicePixelRatio);
  final tagged = <RenderObject, String>{};
  for (final key in layerKeys) {
    for (final e in find.byKey(Key(key)).evaluate()) {
      final root = e.renderObject;
      if (root == null || !walk.painted(root)) continue;
      for (var i = walk.order.indexOf(root); i < walk.order.length; i++) {
        final o = walk.order[i];
        if (walk.enter[o]! > walk.exit[root]!) break;
        if (o is RenderCustomPaint) tagged[o] = key;
      }
    }
  }
  final out = <WeatherLayer>[];
  for (final o in walk.order) {
    if (o is! RenderCustomPaint || !o.hasSize || o.size.isEmpty) continue;
    final rect = _globalRect(o);
    if (rect == null) continue;
    final sight = _sight(o);
    if (sight.alpha <= 0.004) continue;
    final wide =
        rect.width >= 0.9 * view.width && rect.height >= 0.9 * view.height;
    final tag = tagged[o];
    void add(CustomPainter? painter, int step) {
      if (painter == null) return;
      if (tag == null && !_isLayer(painter)) return;
      out.add(
        WeatherLayer(
          o,
          painter,
          step,
          rect,
          sight.clip,
          sight.holes,
          sight.alpha,
          wide,
          _isLayer(painter) ? null : tag,
        ),
      );
    }

    add(o.painter, walk.enter[o]!);
    add(o.foregroundPainter, walk.exit[o]!);
  }
  return out;
}

/// Looks at the screen as it is now: the weather's painters, the controls,
/// and the ink the first lay on the second.
Future<WeatherLook> lookAtWeather(
  WidgetTester tester, {
  List<String> prefixes = const ['tower_'],
  bool pills = false,
  Set<String> cards = const {},
  Set<String> layerKeys = const {},
  bool Function(CustomPainter? painter)? isLayer,
  bool pieceReach = false,
  bool texts = false,
  bool byPainter = false,
}) async {
  _isLayer = isLayer ?? isWeatherPainter;
  try {
    return await _look(
      tester,
      prefixes: prefixes,
      pills: pills,
      cards: cards,
      layerKeys: layerKeys,
      pieceReach: pieceReach,
      texts: texts,
      byPainter: byPainter,
    );
  } finally {
    _isLayer = isWeatherPainter;
  }
}

Future<WeatherLook> _look(
  WidgetTester tester, {
  required List<String> prefixes,
  required bool pills,
  required Set<String> cards,
  required Set<String> layerKeys,
  required bool pieceReach,
  required bool texts,
  required bool byPainter,
}) async {
  final view =
      Offset.zero & (tester.view.physicalSize / tester.view.devicePixelRatio);
  final walk = PaintWalk(tester.binding.renderViews.first);
  final layers = weatherLayers(tester, walk, layerKeys: layerKeys);
  for (final l in layers) {
    l.ownBox = !pieceReach;
  }
  final targets = weatherTargets(
    tester,
    walk,
    prefixes: prefixes,
    pills: pills,
    cards: cards,
  );

  final firstControl = targets.isEmpty
      ? null
      : targets.map((t) => t.firstPaint).reduce(math.min);
  for (final l in layers) {
    l.over = l.wide && (firstControl == null || l.step > firstControl);
  }

  // Which painters are judged against which control: a piece's own (not a
  // layer over the whole screen) that paints after the control's first
  // painted piece, whose reach meets its face; a painter inside a control
  // nested in this one is that one's (a cap on a button of a card rests on
  // the button).
  final above = <WeatherTarget, List<WeatherLayer>>{};
  for (final t in targets) {
    final nested = [
      for (final n in targets)
        if (!identical(n, t) && _within(n.box, t.box)) n,
    ];
    above[t] = [
      for (final l in layers)
        if (!l.wide &&
            l.step > t.firstPaint &&
            l.rect.inflate(_reach).overlaps(t.face) &&
            !nested.any((n) => _within(l.box, n.box)))
          l,
    ];
  }

  // One picture: the whole screen with every painter (is anything drawn at
  // all), then two cells a control, side by side: the ink of the painters
  // above it, and its own body.
  final judged = [
    for (final t in targets)
      if (above[t]!.isNotEmpty) t,
  ];
  var side = view.width.ceilToDouble();
  for (final t in judged) {
    side = math.max(side, t.face.width.ceilToDouble());
  }
  final cells = <(WeatherTarget?, Rect, Offset)>[(null, view, Offset.zero)];
  var y = view.height.ceilToDouble();
  for (final t in judged) {
    cells.add((t, t.face, Offset(0, y)));
    y += t.face.height.ceilToDouble() + 1;
  }
  // A cell a painter class (what does each draw at all), and two a text: the
  // pieces' painters over it, the wide layers over it.
  final names = byPainter
      ? {for (final l in layers) l.name}.toList()
      : const [];
  final nameCells = <(String, Offset)>[];
  for (final name in names) {
    nameCells.add((name, Offset(0, y)));
    y += view.height.ceilToDouble() + 1;
  }
  final said = <RenderParagraph, (WeatherTarget, int, Rect, String)>{};
  if (texts) {
    // A text belongs to the smallest control that holds it.
    for (final t in targets) {
      for (final (step, box, rect, text) in t.texts) {
        final had = said[box];
        if (had == null || _area(t.rect) < _area(had.$1.rect)) {
          said[box] = (t, step, rect, text);
        }
      }
    }
  }
  // A cell for the pieces' painters over the text (null), and one for each
  // class of wide layer over it.
  final textCells = <(RenderParagraph, String?, Offset, List<WeatherLayer>)>[];
  for (final e in said.entries) {
    final (_, step, rect, _) = e.value;
    final groups = <String?, List<WeatherLayer>>{};
    for (final l in layers) {
      if (l.step <= step) continue;
      if (!l.wide && !l.rect.inflate(_reach).overlaps(rect)) continue;
      groups.putIfAbsent(l.wide ? l.name : null, () => []).add(l);
    }
    for (final g in groups.entries) {
      textCells.add((e.key, g.key, Offset(0, y), g.value));
      y += rect.height.ceilToDouble() + 1;
    }
  }
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  for (final (name, at) in nameCells) {
    canvas.save();
    canvas.translate(at.dx, at.dy);
    canvas.clipRect(view);
    for (final l in layers) {
      if (l.name == name) l.paintOn(canvas);
    }
    canvas.restore();
  }
  for (final (box, _, at, over) in textCells) {
    final (_, _, rect, _) = said[box]!;
    final first = over.map((l) => l.step).reduce(math.min);
    canvas.save();
    canvas.translate(at.dx - rect.left, at.dy - rect.top);
    canvas.clipRect(rect);
    final steps = <(int, WeatherLayer?, RenderBox?, Rect?)>[
      for (final l in over) (l.step, l, null, null),
      for (final other in targets) ...[
        for (final (step, plate, r) in other.plates)
          if (step > first && r.overlaps(rect)) (step, null, plate, null),
        for (final (step, r) in other.marks)
          if (step > first && r.overlaps(rect)) (step, null, null, r),
      ],
    ]..sort((a, b) => a.$1.compareTo(b.$1));
    final wiped = <Object>{};
    final clear = Paint()..blendMode = BlendMode.clear;
    for (final (_, layer, plate, mark) in steps) {
      if (layer != null) {
        layer.paintOn(canvas);
      } else if (plate != null) {
        if (wiped.add(plate)) _drawPlate(canvas, plate, wipe: true);
      } else if (wiped.add(mark!)) {
        canvas.drawRect(mark, clear);
      }
    }
    canvas.restore();
  }
  for (final (t, face, at) in cells) {
    canvas.save();
    canvas.translate(at.dx - face.left, at.dy - face.top);
    canvas.clipRect(face);
    if (t == null) {
      for (final l in layers) {
        l.paintOn(canvas);
      }
      // Beside: the layers over the whole screen, at their strength now, in
      // paint order; what a control paints after one of them wipes what it
      // covers. A layer painted before every control (a mist behind the
      // content) is behind the screen, not over it, and is left out.
      canvas.restore();
      canvas.save();
      canvas.translate(side, 0);
      canvas.clipRect(view);
      final over = [
        for (final l in layers)
          if (l.over) l,
      ];
      if (over.isNotEmpty) {
        final first = over.map((l) => l.step).reduce(math.min);
        final steps = <(int, WeatherLayer?, RenderBox?, Rect?)>[
          for (final l in over) (l.step, l, null, null),
          for (final other in targets) ...[
            for (final (step, plate, _) in other.plates)
              if (step > first) (step, null, plate, null),
            for (final (step, rect) in other.marks)
              if (step > first) (step, null, null, rect),
          ],
        ]..sort((a, b) => a.$1.compareTo(b.$1));
        final wiped = <Object>{};
        final clear = Paint()..blendMode = BlendMode.clear;
        for (final (_, layer, plate, mark) in steps) {
          if (layer != null) {
            layer.paintOn(canvas, real: true);
          } else if (plate != null) {
            if (wiped.add(plate)) _drawPlate(canvas, plate, wipe: true);
          } else if (wiped.add(mark!)) {
            canvas.drawRect(mark, clear);
          }
        }
      }
    } else {
      // In paint order: the painters above the control lay their ink, and
      // every plate, text and picture of a control painted after them wipes
      // what it covers.
      final first = above[t]!.map((l) => l.step).reduce(math.min);
      final steps = <(int, WeatherLayer?, RenderBox?, Rect?)>[
        for (final l in above[t]!) (l.step, l, null, null),
        for (final other in targets) ...[
          for (final (step, plate, rect) in other.plates)
            if (step > first && rect.overlaps(face)) (step, null, plate, null),
          for (final (step, rect) in other.marks)
            if (step > first && rect.overlaps(face)) (step, null, null, rect),
        ],
      ]..sort((a, b) => a.$1.compareTo(b.$1));
      final wiped = <Object>{};
      final clear = Paint()..blendMode = BlendMode.clear;
      for (final (_, layer, plate, mark) in steps) {
        if (layer != null) {
          layer.paintOn(canvas);
        } else if (plate != null) {
          if (wiped.add(plate)) _drawPlate(canvas, plate, wipe: true);
        } else if (wiped.add(mark!)) {
          canvas.drawRect(mark, clear);
        }
      }
    }
    canvas.restore();
    if (t == null) continue;
    // Its body, beside: its plates by their own paint, its texts and
    // pictures as their boxes.
    canvas.save();
    canvas.translate(side + at.dx - face.left, at.dy - face.top);
    canvas.clipRect(face);
    for (final (_, plate, _) in t.plates) {
      _drawPlate(canvas, plate);
    }
    final solid = Paint()..color = const Color(0xFF000000);
    for (final (_, mark) in t.marks) {
      canvas.drawRect(mark, solid);
    }
    canvas.restore();
  }
  final picture = recorder.endRecording();
  final w = (side * 2).toInt(), h = y.toInt();
  final bytes = (await tester.runAsync(() async {
    final image = await picture.toImage(w, h);
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    image.dispose();
    return data;
  }))!;
  picture.dispose();

  // The weather's pixels in [cell]; with [body], only those that lie on the
  // control's own body ([body] to the right of the cell).
  int inkIn(Rect cell, {int body = 0, int alpha = weatherInkAlpha}) {
    var n = 0;
    final x0 = cell.left.floor(), x1 = math.min(w, cell.right.ceil());
    final y0 = cell.top.floor(), y1 = math.min(h, cell.bottom.ceil());
    for (var py = y0; py < y1; py++) {
      var i = (py * w + x0) * 4 + 3;
      for (var px = x0; px < x1; px++, i += 4) {
        if (bytes.getUint8(i) < alpha) continue;
        if (body > 0 && bytes.getUint8(i + body * 4) < weatherBodyAlpha) {
          continue;
        }
        n++;
      }
    }
    return n;
  }

  var screenInk = 0;
  final findings = <WeatherFinding>[];
  for (final (t, face, at) in cells) {
    if (t == null) {
      screenInk = inkIn(at & face.size);
    } else {
      findings.add(
        WeatherFinding(t, above[t]!, inkIn(at & face.size, body: side.toInt())),
      );
    }
  }
  for (final t in targets) {
    if (above[t]!.isEmpty) findings.add(WeatherFinding(t, const [], 0));
  }
  final near = targets
      .where((t) => layers.any((l) => l.rect.inflate(_reach).overlaps(t.face)))
      .length;
  final vw = view.width.toInt(), vh = view.height.toInt();
  final wash = Uint8List(vw * vh * 4);
  final all = bytes.buffer.asUint8List();
  for (var row = 0; row < vh; row++) {
    final from = (row * w + side.toInt()) * 4;
    wash.setRange(row * vw * 4, (row + 1) * vw * 4, all, from);
  }
  final inkBy = {
    for (final (name, at) in nameCells) name: inkIn(at & view.size),
  };
  final byText = <RenderParagraph, WeatherTextFinding>{};
  for (final (box, name, at, over) in textCells) {
    final (target, _, rect, text) = said[box]!;
    final found = byText.putIfAbsent(
      box,
      () => WeatherTextFinding(target, text, rect),
    );
    final ink = inkIn(at & rect.size, alpha: weatherTextAlpha);
    if (name == null) {
      found.pieceInk = ink;
      found.piecePainters.addAll(over.map((l) => l.name));
    } else {
      found.wideInk[name] = ink;
    }
  }
  final textFindings = byText.values.toList();
  return WeatherLook(
    layers,
    targets,
    findings,
    screenInk,
    near,
    wash,
    vw,
    vh,
    texts: textFindings,
    inkBy: inkBy,
  );
}
