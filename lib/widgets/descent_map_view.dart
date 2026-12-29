// The Green Descent's map, as the player sees it (the user's choice of
// 5 December 2026, docs/maps/descent/): one depth at a time with the whole
// route as a strip on the left ([DescentDepthView]), and the whole route as
// one map that scrolls down when the strip is tapped ([DescentRouteMap]).
// All 24 depths show from the start, every node with its kind.
//
// It draws Core's map (lib/data/tower/descent_map.dart) and the path taken;
// it holds no rule. No screen opens it yet: the run is Core's next step.
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/tower/descent_map.dart';
import '../data/tower/tower_descent.dart'
    show descentMapOfRun, descentNodeIsElite;
import '../data/tower/tower_hero.dart' show TowerData;
import '../data/tower/tower_run.dart' show TowerRun;
import '../l10n/app_locale.dart';
import '../l10n/app_strings.dart';
import '../screens/tower/ink/ink_palette.dart';
import '../theme/stitched_ink.dart' show InkFonts;
import 'head_avatar.dart';

/// How a node stands for the party.
enum DescentNodeState {
  /// On the path taken, above the party.
  travelled,

  /// Where the party stands.
  here,

  /// One step down from where the party stands.
  next,

  /// Further down, on a way that can still be taken.
  ahead,

  /// No way leads there any more.
  lost,
}

/// Where the party is on [map]: the [path] it took (node ids, the way in
/// first; empty before the first step) and what follows from it.
class DescentProgress {
  DescentProgress(this.map, List<String> path, {this.elite = const {}})
      : path = List.unmodifiable(path),
        assert(path.isEmpty || descentPathValid(map, path)) {
    final from = here;
    if (from == null) {
      _next.add(map.entry.id);
      _open.addAll(map.nodes.keys);
      return;
    }
    _next.addAll(from.next);
    final queue = [...from.next];
    while (queue.isNotEmpty) {
      final id = queue.removeLast();
      if (!_open.add(id)) continue;
      queue.addAll(map.nodes[id]!.next);
    }
  }

  /// The progress of a descent [run] (its map from its seed, its path).
  /// With the Tower's [data], the Fight nodes whose fight rolled its Elite
  /// show the skull (#1860, Core's descentNodeIsElite): the map never says
  /// "Fight" for an Elite.
  factory DescentProgress.ofRun(TowerRun run, {TowerData? data}) {
    final map = descentMapOfRun(run);
    return DescentProgress(
      map,
      run.path,
      elite: {
        if (data != null)
          for (final n in map.nodes.values)
            if (n.kind == DescentNodeKind.fight &&
                descentNodeIsElite(run, n, data))
              n.id,
      },
    );
  }

  final DescentMap map;
  final List<String> path;

  /// The Fight nodes whose fight is an Elite (shown as Elite nodes).
  final Set<String> elite;

  /// The kind a node shows: an Elite for a Fight node whose fight is one.
  DescentNodeKind kindOf(DescentNode n) =>
      n.kind == DescentNodeKind.fight && elite.contains(n.id)
          ? DescentNodeKind.elite
          : n.kind;
  final Set<String> _next = {};
  final Set<String> _open = {};

  /// The node stood on; null before the way in.
  DescentNode? get here => path.isEmpty ? null : map.nodes[path.last];

  /// The depth stood on (0 before the way in).
  int get depth => here?.depth ?? 0;

  /// The nodes one step down.
  List<DescentNode> get ways => [
        for (final n in map.nodes.values)
          if (_next.contains(n.id)) n,
      ]..sort((a, b) => a.lane.compareTo(b.lane));

  DescentNodeState stateOf(String id) {
    if (path.isNotEmpty && path.last == id) return DescentNodeState.here;
    if (path.contains(id)) return DescentNodeState.travelled;
    if (_next.contains(id)) return DescentNodeState.next;
    if (_open.contains(id)) return DescentNodeState.ahead;
    return DescentNodeState.lost;
  }

  /// Whether the step from [a] down to [b] was walked.
  bool walked(String a, String b) {
    final i = path.indexOf(a);
    return i >= 0 && i + 1 < path.length && path[i + 1] == b;
  }
}

/// The app's language, read where the widget is built.
AppLanguage _languageOf(BuildContext context) =>
    ProviderScope.containerOf(context).read(appLanguageProvider);

/// The string key of a node kind's name.
String descentKindKey(DescentNodeKind kind) => 'descent_kind_${kind.name}';

/// The Descent's green: the ink palette's verdigris, for moss and vine.
const Color descentMoss = inkVerdigris;

/// The sign of a node kind, drawn in [colour] round [c] in a square of
/// [size]; [ground] is the colour behind it (for the holes in a sign).
/// Placeholders until Art draws the set.
void paintDescentSign(
  Canvas canvas,
  DescentNodeKind kind,
  Offset c,
  double size,
  Color colour,
  Color ground,
) {
  final r = size / 2;
  final p = Paint()
    ..color = colour
    ..isAntiAlias = false;
  final hole = Paint()
    ..color = ground
    ..isAntiAlias = false;
  void box(double a, double b, double d, double e, [Paint? paint]) =>
      canvas.drawRect(
        Rect.fromLTRB(c.dx + a * r, c.dy + b * r, c.dx + d * r, c.dy + e * r),
        paint ?? p,
      );
  switch (kind) {
    case DescentNodeKind.fight:
      // A sword, point down.
      box(-.15, -1, .15, .45);
      box(-.6, .3, .6, .55);
      box(-.15, .55, .15, 1);
    case DescentNodeKind.elite:
      // A skull.
      box(-.8, -.9, .8, .3);
      box(-.5, .3, .5, 1);
      box(-.55, -.4, -.15, 0, hole);
      box(.15, -.4, .55, 0, hole);
    case DescentNodeKind.event:
      // A question mark.
      box(-.6, -1, .6, -.65);
      box(.3, -.65, .65, -.1);
      box(-.15, -.1, .65, .2);
      box(-.15, .2, .2, .45);
      box(-.15, .7, .2, 1);
      box(-.65, -.65, -.3, -.35);
    case DescentNodeKind.rest:
      // A camp fire.
      canvas.drawPath(
        Path()
          ..moveTo(c.dx, c.dy - r)
          ..lineTo(c.dx + r * .75, c.dy + r * .45)
          ..lineTo(c.dx, c.dy + r * .7)
          ..lineTo(c.dx - r * .75, c.dy + r * .45)
          ..close(),
        p,
      );
      box(-1, .75, 1, 1);
    case DescentNodeKind.shop:
      // A coin.
      box(-.5, -1, .5, 1);
      box(-1, -.5, 1, .5);
      box(-.8, -.8, .8, .8);
      box(-.15, -.5, .15, .5, hole);
    case DescentNodeKind.treasure:
      // A chest.
      box(-1, -.7, 1, .9);
      box(-1, -.15, 1, .05, hole);
      box(-.18, -.3, .18, .3, hole);
    case DescentNodeKind.gate:
      // An arch.
      box(-1, -.6, 1, 1);
      box(-.7, -1, .7, -.6);
      box(-.45, -.2, .45, 1, hole);
    case DescentNodeKind.midBoss:
    case DescentNodeKind.heart:
      // A horned skull.
      box(-.75, -.55, .75, .45);
      box(-.45, .45, .45, 1);
      box(-1, -1, -.6, -.3);
      box(.6, -1, 1, -.3);
      box(-.45, -.2, -.12, .12, hole);
      box(.12, -.2, .45, .12, hole);
  }
}

/// Where the nodes of a map sit in a box, and how big they are drawn.
class DescentLayout {
  const DescentLayout({
    required this.width,
    required this.rowHeight,
    required this.node,
    this.top = 0,
    this.mini = false,
  });

  final double width;
  final double rowHeight;

  /// The side of a node's box.
  final double node;

  /// The space above the first depth.
  final double top;

  /// Small marks without signs (the strip).
  final bool mini;

  double get height => top + rowHeight * descentDepths;

  Offset at(DescentNode n) => Offset(
        width * (0.5 + (n.lane - descentMiddleLane) * (mini ? 0.3 : 0.32)),
        top + (n.depth - 0.5) * rowHeight,
      );

  /// The node under [p], within a finger's reach of its box.
  DescentNode? hit(DescentMap map, Offset p) {
    final reach = math.max(node, 44.0) / 2;
    for (final n in map.nodes.values) {
      final c = at(n);
      if ((p.dx - c.dx).abs() <= reach && (p.dy - c.dy).abs() <= reach) {
        return n;
      }
    }
    return null;
  }
}

/// The route: its paths, then its nodes.
class DescentRoutePainter extends CustomPainter {
  DescentRoutePainter({
    required this.progress,
    required this.layout,
    this.selected,
    this.fell = const {},
    this.head = true,
  });

  final DescentProgress progress;
  final DescentLayout layout;

  /// A drawn head on the node stood on (off where the host lays the hero's
  /// own head over it).
  final bool head;

  /// The node picked (a brighter frame).
  final String? selected;

  /// Nodes the party fell into (a collapsing floor): the step down to each
  /// carries a "fell" mark.
  final Set<String> fell;

  static const Color _done = inkGold;
  static const Color _ground = Color(0xFF14181B);
  static const Color _doneGround = Color(0xFF2E2713);

  @override
  void paint(Canvas canvas, Size size) {
    final map = progress.map;
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..isAntiAlias = false;
    // The paths: right-angled runs, like channels cut in stone.
    for (final pass in [0, 1, 2]) {
      for (final n in map.nodes.values) {
        for (final id in n.next) {
          final walked = progress.walked(n.id, id);
          final open = progress.stateOf(n.id) == DescentNodeState.here;
          final rank = walked ? 2 : (open ? 1 : 0);
          if (rank != pass) continue;
          final lostWay = progress.stateOf(id) == DescentNodeState.lost ||
              (progress.stateOf(n.id) == DescentNodeState.lost);
          final a = layout.at(n), b = layout.at(map.nodes[id]!);
          final mid = (a.dy + b.dy) / 2;
          final path = Path()
            ..moveTo(a.dx, a.dy)
            ..lineTo(a.dx, mid)
            ..lineTo(b.dx, mid)
            ..lineTo(b.dx, b.dy);
          line
            ..color = walked
                ? _done
                : open
                    ? inkPaper
                    : lostWay
                        ? inkIron.withValues(alpha: 0.55)
                        : inkGrey.withValues(alpha: 0.75)
            ..strokeWidth =
                layout.mini ? (walked ? 2 : 1) : (walked ? 3 : (open ? 2 : 1));
          if (walked || open) {
            canvas.drawPath(path, line);
          } else {
            _dashed(canvas, path, line, layout.mini ? 3 : 5);
          }
          if (walked && fell.contains(id) && !layout.mini) {
            // Fell: two chevrons pointing down on the last run.
            final x = b.dx, y = (mid + b.dy) / 2 - layout.node / 4;
            final mark = Paint()
              ..color = inkRed
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2;
            for (final dy in [-3.0, 3.0]) {
              canvas.drawPath(
                Path()
                  ..moveTo(x - 5, y + dy - 3)
                  ..lineTo(x, y + dy + 2)
                  ..lineTo(x + 5, y + dy - 3),
                mark,
              );
            }
          }
        }
      }
    }
    for (final n in map.nodes.values) {
      _node(canvas, n);
    }
  }

  void _dashed(Canvas canvas, Path path, Paint paint, double dash) {
    for (final m in path.computeMetrics()) {
      for (var d = 0.0; d < m.length; d += dash * 2) {
        canvas.drawPath(m.extractPath(d, math.min(d + dash, m.length)), paint);
      }
    }
  }

  void _node(Canvas canvas, DescentNode n) {
    final state = progress.stateOf(n.id);
    final c = layout.at(n);
    final big =
        n.kind == DescentNodeKind.midBoss || n.kind == DescentNodeKind.heart;
    final fill = Paint()..isAntiAlias = false;
    final edge = Paint()
      ..isAntiAlias = false
      ..style = PaintingStyle.stroke;
    final colour = switch (state) {
      DescentNodeState.travelled => _done,
      DescentNodeState.here || DescentNodeState.next => inkPaper,
      DescentNodeState.ahead => inkGrey,
      DescentNodeState.lost => inkIron,
    };
    if (layout.mini) {
      final q = layout.node / 2;
      final r = Rect.fromCenter(
        center: c,
        width: big ? q * 3 : q * 2,
        height: q * 2,
      );
      if (big) {
        canvas.drawRect(r, fill..color = inkRed);
        return;
      }
      if (state == DescentNodeState.next) {
        canvas.drawRect(r, fill..color = _ground);
        canvas.drawRect(
          r,
          edge
            ..color = inkPaper
            ..strokeWidth = 1,
        );
      } else {
        canvas.drawRect(r, fill..color = colour);
      }
      if (state == DescentNodeState.here) {
        canvas.drawCircle(
          c,
          q * 2.2,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5
            ..color = _done,
        );
      }
      return;
    }
    final s = layout.node;
    final r = Rect.fromCenter(center: c, width: big ? s * 1.3 : s, height: s);
    final ground = state == DescentNodeState.travelled ? _doneGround : _ground;
    canvas.drawRect(r, fill..color = ground);
    final lit = state == DescentNodeState.here ||
        state == DescentNodeState.next ||
        n.id == selected;
    canvas.drawRect(
      r,
      edge
        ..color = big ? inkRed : colour
        ..strokeWidth = lit || big ? 2 : 1,
    );
    if (state == DescentNodeState.next) {
      // Corner studs: reachable now, told by shape as well as colour.
      for (final corner in [
        r.topLeft,
        r.topRight,
        r.bottomLeft,
        r.bottomRight,
      ]) {
        canvas.drawRect(
          Rect.fromCenter(center: corner, width: 5, height: 5),
          fill..color = n.id == selected ? _done : inkPaper,
        );
      }
    }
    if (n.id == selected) {
      canvas.drawRect(
        r.inflate(3),
        edge
          ..color = _done
          ..strokeWidth = 2,
      );
    }
    paintDescentSign(canvas, progress.kindOf(n), c, s * 0.5, colour, ground);
    if (state == DescentNodeState.here && head) {
      // The party: a hooded head on the node's corner.
      final h = Offset(r.right - 2, r.top + 2);
      final hr = s * 0.24;
      canvas.drawCircle(h, hr + 1.5, Paint()..color = inkBlack);
      canvas.drawCircle(h, hr, Paint()..color = inkGrey);
      canvas.drawArc(
        Rect.fromCircle(center: h, radius: hr + 1.5),
        math.pi,
        math.pi,
        true,
        Paint()..color = inkPaper,
      );
    }
  }

  @override
  bool shouldRepaint(DescentRoutePainter old) =>
      old.progress != progress ||
      old.selected != selected ||
      old.layout.width != layout.width ||
      old.layout.rowHeight != layout.rowHeight ||
      old.layout.node != layout.node ||
      old.fell != fell;
}

/// The four stretches of the descent as thin brackets down an edge (as the
/// Tower's rail brackets its three bands): the one stood in lit in paper.
class DescentStretchPainter extends CustomPainter {
  const DescentStretchPainter({
    required this.rowHeight,
    required this.top,
    required this.depth,
  });

  final double rowHeight;
  final double top;

  /// The depth stood on.
  final int depth;

  @override
  void paint(Canvas canvas, Size size) {
    final x = size.width / 2;
    for (var k = 0; k < 4; k++) {
      final y0 = top + k * 6 * rowHeight + 3;
      final y1 = top + (k + 1) * 6 * rowHeight - 3;
      final paint = Paint()
        ..isAntiAlias = false
        ..strokeWidth = 1.5
        ..color =
            descentStretchOf(math.max(1, depth)) == k ? inkPaper : inkSlate;
      canvas.drawLine(Offset(x, y0), Offset(x, y1), paint);
      canvas.drawLine(Offset(x, y0), Offset(x + 3, y0), paint);
      canvas.drawLine(Offset(x, y1), Offset(x + 3, y1), paint);
    }
  }

  @override
  bool shouldRepaint(DescentStretchPainter old) =>
      old.rowHeight != rowHeight || old.top != top || old.depth != depth;
}

/// The ruin behind the map: a wall of stone blocks, moss on their tops, a
/// vine down each side. Drawn once from [seed]; it never moves.
class DescentWallPainter extends CustomPainter {
  const DescentWallPainter({required this.seed, this.vines = true});

  final int seed;
  final bool vines;

  @override
  void paint(Canvas canvas, Size size) {
    final rnd = math.Random(seed);
    // The blocks of an odd row start left of the box: keep them inside it.
    canvas.clipRect(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, Paint()..color = inkBlack);
    final block = Paint()..isAntiAlias = false;
    final ink = Paint()
      ..isAntiAlias = false
      ..color = inkBlack
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    var row = 0;
    for (var y = 0.0; y < size.height; row++) {
      final h = 14.0 + rnd.nextInt(3) * 2;
      for (var x = row.isOdd ? -14.0 : 0.0; x < size.width;) {
        final w = 26.0 + rnd.nextInt(3) * 7;
        if (rnd.nextDouble() < 0.82) {
          final r = Rect.fromLTWH(x + 1, y + 1, w - 2, h - 2);
          canvas.drawRect(
            r,
            block
              ..color = rnd.nextBool()
                  ? const Color(0xFF12161A)
                  : const Color(0xFF161B1E),
          );
          canvas.drawRect(r, ink);
          if (rnd.nextDouble() < 0.3) {
            canvas.drawRect(
              Rect.fromLTWH(x + 1, y + 1, w - 2, 3),
              block..color = descentMoss.withValues(alpha: 0.9),
            );
          }
        }
        x += w;
      }
      y += h;
    }
    if (!vines) return;
    final vine = Paint()
      ..color = descentMoss
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..isAntiAlias = false;
    final leaf = Paint()
      ..color = descentMoss
      ..isAntiAlias = false;
    for (final x0 in [5.0, size.width - 5]) {
      final path = Path()..moveTo(x0, 0);
      for (var y = 22.0; y < size.height + 22; y += 22) {
        final x = x0 + rnd.nextInt(7) - 3;
        path.lineTo(x, y);
        if (rnd.nextBool()) {
          final s = x0 < size.width / 2 ? 1.0 : -1.0;
          canvas.drawRect(
            Rect.fromLTWH(x + (s > 0 ? 2 : -9), y - 3, 7, 5),
            leaf,
          );
        }
      }
      canvas.drawPath(path, vine);
    }
  }

  @override
  bool shouldRepaint(DescentWallPainter old) =>
      old.seed != seed || old.vines != vines;
}

/// The whole route as a narrow strip: small marks, the depth stood on
/// framed. A tap anywhere on it calls [onOpen].
class DescentMiniMap extends StatelessWidget {
  const DescentMiniMap({
    super.key,
    required this.progress,
    required this.width,
    this.onOpen,
  });

  final DescentProgress progress;
  final double width;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final language = _languageOf(context);
    return Semantics(
      button: onOpen != null,
      label: trFor(language, 'descent_open_map'),
      child: GestureDetector(
        key: const Key('descent_minimap'),
        behavior: HitTestBehavior.opaque,
        onTap: onOpen,
        child: SizedBox(
          width: width,
          child: ColoredBox(
            color: inkBlack,
            child: LayoutBuilder(
              builder: (context, box) {
                final row = (box.maxHeight - 16) / descentDepths;
                final layout = DescentLayout(
                  width: width,
                  rowHeight: row,
                  node: math.min(8, row * 0.55),
                  top: 8,
                  mini: true,
                );
                final depth = math.max(1, progress.depth);
                return RepaintBoundary(
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: CustomPaint(
                          painter: DescentRoutePainter(
                            progress: progress,
                            layout: layout,
                          ),
                        ),
                      ),
                      Positioned(
                        left: 0,
                        top: 0,
                        bottom: 0,
                        width: 6,
                        child: CustomPaint(
                          painter: DescentStretchPainter(
                            rowHeight: row,
                            top: 8,
                            depth: depth,
                          ),
                        ),
                      ),
                      // The depth stood on and the one below it.
                      Positioned(
                        left: 2,
                        right: 2,
                        top: 8 + (depth - 1) * row - 2,
                        height:
                            math.min(2, descentDepths - depth + 1) * row + 4,
                        child: IgnorePointer(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: inkGold.withValues(alpha: 0.7),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// The whole route as one map that scrolls down, on the ruin's wall. A tap
/// on a node calls [onNode]; the node picked wears a gold frame.
class DescentRouteMap extends StatefulWidget {
  const DescentRouteMap({
    super.key,
    required this.progress,
    this.selected,
    this.onNode,
    this.fell = const {},
  });

  final DescentProgress progress;
  final String? selected;
  final ValueChanged<DescentNode>? onNode;
  final Set<String> fell;

  @override
  State<DescentRouteMap> createState() => _DescentRouteMapState();
}

class _DescentRouteMapState extends State<DescentRouteMap> {
  ScrollController? _scroll;

  @override
  void dispose() {
    _scroll?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final narrow = box.maxWidth < 360;
        final layout = DescentLayout(
          width: box.maxWidth - 28,
          rowHeight: narrow ? 58 : 72,
          node: narrow ? 34 : 40,
          top: 12,
        );
        // Open on the depth stood on, a row and a half from the top.
        _scroll ??= ScrollController(
          initialScrollOffset: math.max(
            0,
            math.min(
              layout.height + 24 - box.maxHeight,
              (widget.progress.depth - 1.5) * layout.rowHeight,
            ),
          ),
        );
        final language = _languageOf(context);
        final numbers = Theme.of(context).textTheme.labelSmall?.copyWith(
              fontFamily: InkFonts.system,
              fontSize: 12,
              color: inkGrey,
            );
        return SingleChildScrollView(
          key: const Key('descent_route_scroll'),
          controller: _scroll,
          child: SizedBox(
            height: layout.height + 24,
            child: Stack(
              children: [
                Positioned.fill(
                  child: RepaintBoundary(
                    child: CustomPaint(
                      painter: DescentWallPainter(
                        seed: widget.progress.map.seed,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 2,
                  top: 0,
                  width: 8,
                  height: layout.height,
                  child: CustomPaint(
                    key: const Key('descent_route_stretches'),
                    painter: DescentStretchPainter(
                      rowHeight: layout.rowHeight,
                      top: layout.top,
                      depth: widget.progress.depth,
                    ),
                  ),
                ),
                for (var d = 1; d <= descentDepths; d++)
                  Positioned(
                    left: 12,
                    top: layout.top + (d - 0.5) * layout.rowHeight - 8,
                    child: Text(
                      '$d',
                      style: d == widget.progress.depth
                          ? numbers?.copyWith(color: inkGold)
                          : numbers,
                    ),
                  ),
                Positioned(
                  left: 28,
                  top: 0,
                  width: layout.width,
                  height: layout.height,
                  child: Semantics(
                    label: trFor(language, 'descent_route'),
                    child: GestureDetector(
                      key: const Key('descent_route'),
                      behavior: HitTestBehavior.opaque,
                      onTapUp: (t) {
                        final n = layout.hit(
                          widget.progress.map,
                          t.localPosition,
                        );
                        if (n != null) widget.onNode?.call(n);
                      },
                      child: CustomPaint(
                        painter: DescentRoutePainter(
                          progress: widget.progress,
                          layout: layout,
                          selected: widget.selected,
                          fell: widget.fell,
                          head: false,
                        ),
                      ),
                    ),
                  ),
                ),
                if (widget.progress.here case final here?)
                  Positioned(
                    key: const Key('descent_route_head'),
                    left: 28 + layout.at(here).dx + layout.node / 2 - 13,
                    top: layout.at(here).dy - layout.node / 2 - 9,
                    width: 22,
                    height: 22,
                    child: const IgnorePointer(
                      child: HeadAvatar(id: 'hero', name: '', size: 22),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// A node as a card: its sign, its name and one line.
class DescentNodeCard extends StatelessWidget {
  const DescentNodeCard({
    super.key,
    required this.kind,
    this.line,
    this.then = const [],
    this.lit = false,
    this.done = false,
    this.warning,
    this.onTap,
  });

  final DescentNodeKind kind;

  /// The fight's condition told before it (an Ambush, the Dark), as the
  /// Tower's red tag: one line under the name, none when there is none.
  final Widget? warning;

  /// What the node holds, in one line (Core's and Narrative's to give).
  final String? line;

  /// What this way leads to next: the signs of the nodes below it.
  final List<DescentNodeKind> then;
  final bool lit;

  /// The node stood on, already played.
  final bool done;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final language = _languageOf(context);
    final text = Theme.of(context).textTheme;
    final colour = done ? inkGold : inkPaper;
    final ground = done ? const Color(0xFF2E2713) : const Color(0xFF14181B);
    return Semantics(
      button: onTap != null,
      selected: lit,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
          decoration: BoxDecoration(
            color: ground,
            border: Border.all(
              color: done ? inkGold : (lit ? inkPaper : inkIron),
              width: lit ? 2 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  SizedBox(
                    width: 30,
                    height: 30,
                    child: CustomPaint(
                      painter: _SignPainter(kind, colour, ground, 22),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          trFor(language, descentKindKey(kind)),
                          style: text.titleMedium?.copyWith(
                            fontFamily: InkFonts.display,
                            fontSize: 17,
                            color: colour,
                          ),
                        ),
                        if (line != null)
                          Text(
                            line!,
                            style: text.bodySmall?.copyWith(
                              fontFamily: InkFonts.prose,
                              fontSize: 13,
                              color: inkGrey,
                            ),
                          ),
                        if (warning case final w?)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: w,
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              if (then.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Row(
                    children: [
                      Text(
                        trFor(language, 'descent_then'),
                        style: text.labelSmall?.copyWith(
                          fontFamily: InkFonts.system,
                          fontSize: 12,
                          color: inkGrey,
                        ),
                      ),
                      for (final k in then)
                        Padding(
                          padding: const EdgeInsets.only(left: 6),
                          child: Container(
                            width: 22,
                            height: 22,
                            decoration: BoxDecoration(
                              border: Border.all(color: inkIron),
                            ),
                            child: CustomPaint(
                              painter: _SignPainter(k, inkGrey, ground, 12),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SignPainter extends CustomPainter {
  const _SignPainter(this.kind, this.colour, this.ground, this.size);

  final DescentNodeKind kind;
  final Color colour, ground;
  final double size;

  @override
  void paint(Canvas canvas, Size box) => paintDescentSign(
        canvas,
        kind,
        box.center(Offset.zero),
        size,
        colour,
        ground,
      );

  @override
  bool shouldRepaint(_SignPainter old) =>
      old.kind != kind || old.colour != colour || old.ground != ground;
}

/// One depth at a time: the route's strip on the left, and beside it where
/// the party stands and a card for each way down. A tap on the strip opens
/// the whole map ([onOpenMap]); "Go down" calls [onGo] with the way picked.
class DescentDepthView extends StatefulWidget {
  const DescentDepthView({
    super.key,
    required this.progress,
    this.lineOf,
    this.warningOf,
    this.onGo,
    this.onOpenMap,
  });

  final DescentProgress progress;

  /// One line on what a node holds; null shows the name alone.
  final String? Function(DescentNode node)? lineOf;

  /// The warning a way's card shows (DescentNodeCard.warning); null, none.
  final Widget? Function(DescentNode node)? warningOf;
  final ValueChanged<DescentNode>? onGo;
  final VoidCallback? onOpenMap;

  @override
  State<DescentDepthView> createState() => _DescentDepthViewState();
}

class _DescentDepthViewState extends State<DescentDepthView> {
  String? _picked;

  @override
  void didUpdateWidget(DescentDepthView old) {
    super.didUpdateWidget(old);
    if (old.progress.path.length != widget.progress.path.length) _picked = null;
  }

  @override
  Widget build(BuildContext context) {
    final language = _languageOf(context);
    final text = Theme.of(context).textTheme;
    final progress = widget.progress;
    final ways = progress.ways;
    final picked = ways.length == 1
        ? ways.first
        : ways.where((n) => n.id == _picked).firstOrNull;
    final here = progress.here;
    final label = text.labelSmall?.copyWith(
      fontFamily: InkFonts.system,
      fontSize: 12,
      color: inkGrey,
    );
    return LayoutBuilder(
      builder: (context, box) {
        final strip = box.maxWidth < 360 ? 56.0 : 64.0;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DescentMiniMap(
              progress: progress,
              width: strip,
              onOpen: widget.onOpenMap,
            ),
            const VerticalDivider(width: 1, thickness: 1, color: inkIron),
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: RepaintBoundary(
                      child: CustomPaint(
                        painter: DescentWallPainter(
                          seed: progress.map.seed,
                          vines: false,
                        ),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: ColoredBox(color: inkBlack.withValues(alpha: 0.45)),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          trFor(language, 'descent_depth_of')
                              .replaceAll(
                                '{n}',
                                '${math.max(1, progress.depth)}',
                              )
                              .replaceAll('{max}', '$descentDepths'),
                          key: const Key('descent_depth_label'),
                          style: label,
                        ),
                        const SizedBox(height: 6),
                        if (here != null)
                          DescentNodeCard(
                            key: const Key('descent_here'),
                            kind: progress.kindOf(here),
                            done: true,
                          ),
                        const SizedBox(height: 12),
                        if (ways.isNotEmpty)
                          Text(
                            trFor(
                              language,
                              ways.length == 1
                                  ? 'descent_one_way'
                                  : 'descent_ways',
                            ).replaceAll('{n}', '${ways.length}'),
                            style: label,
                          ),
                        const SizedBox(height: 6),
                        Expanded(
                          child: SingleChildScrollView(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                for (final n in ways)
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 8),
                                    child: DescentNodeCard(
                                      key: Key('descent_way_${n.id}'),
                                      kind: progress.kindOf(n),
                                      line: widget.lineOf?.call(n),
                                      warning: widget.warningOf?.call(n),
                                      then: [
                                        for (final m in progress.map.nextOf(
                                          n.id,
                                        ))
                                          progress.kindOf(m),
                                      ],
                                      lit: picked?.id == n.id,
                                      onTap: () =>
                                          setState(() => _picked = n.id),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerRight,
                          child: DescentGoButton(
                            onTap: picked == null || widget.onGo == null
                                ? null
                                : () => widget.onGo!(picked),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

/// "Go down": the ink's red slab; dim until a way is picked.
class DescentGoButton extends StatelessWidget {
  const DescentGoButton({super.key, this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final language = _languageOf(context);
    return Semantics(
      button: true,
      enabled: onTap != null,
      child: GestureDetector(
        key: const Key('descent_go'),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48, minWidth: 110),
          padding: const EdgeInsets.symmetric(horizontal: 18),
          alignment: Alignment.center,
          color: onTap == null ? inkRedDeep.withValues(alpha: 0.5) : inkRed,
          child: Text(
            trFor(language, 'descent_go'),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontFamily: InkFonts.display,
                  fontSize: 17,
                  color: onTap == null ? inkGrey : inkPaper,
                ),
          ),
        ),
      ),
    );
  }
}

/// The whole map as a page: the route, and at its foot the node picked
/// with "Go down" when it is one step away.
class DescentMapScreen extends StatefulWidget {
  const DescentMapScreen({
    super.key,
    required this.progress,
    this.lineOf,
    this.warningOf,
    this.onGo,
    this.fell = const {},
  });

  final DescentProgress progress;
  final String? Function(DescentNode node)? lineOf;

  /// The warning the picked node's card shows (DescentNodeCard.warning).
  final Widget? Function(DescentNode node)? warningOf;

  /// Called with the way picked; the page closes first.
  final ValueChanged<DescentNode>? onGo;
  final Set<String> fell;

  @override
  State<DescentMapScreen> createState() => _DescentMapScreenState();
}

class _DescentMapScreenState extends State<DescentMapScreen> {
  DescentNode? _picked;

  @override
  Widget build(BuildContext context) {
    final language = _languageOf(context);
    final text = Theme.of(context).textTheme;
    final picked = _picked;
    final canGo = picked != null &&
        widget.progress.stateOf(picked.id) == DescentNodeState.next;
    return Scaffold(
      backgroundColor: inkBlack,
      appBar: AppBar(
        backgroundColor: inkBlack,
        foregroundColor: inkPaper,
        title: Text(
          trFor(language, 'descent_title'),
          style: text.titleLarge?.copyWith(
            fontFamily: InkFonts.display,
            color: inkPaper,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: DescentRouteMap(
                progress: widget.progress,
                selected: picked?.id,
                fell: widget.fell,
                onNode: (n) => setState(() => _picked = n),
              ),
            ),
            Container(
              decoration: const BoxDecoration(
                color: inkBlack,
                border: Border(top: BorderSide(color: inkIron)),
              ),
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              child: Row(
                children: [
                  Expanded(
                    child: picked == null
                        ? Text(
                            trFor(language, 'descent_tap_node'),
                            key: const Key('descent_map_hint'),
                            style: text.bodySmall?.copyWith(
                              fontFamily: InkFonts.prose,
                              fontSize: 13,
                              color: inkGrey,
                            ),
                          )
                        : DescentNodeCard(
                            key: const Key('descent_map_picked'),
                            kind: widget.progress.kindOf(picked),
                            line: widget.lineOf?.call(picked),
                            warning: widget.warningOf?.call(picked),
                            lit: canGo,
                            done: widget.progress.stateOf(picked.id) ==
                                    DescentNodeState.travelled ||
                                widget.progress.stateOf(picked.id) ==
                                    DescentNodeState.here,
                          ),
                  ),
                  if (canGo && widget.onGo != null) ...[
                    const SizedBox(width: 10),
                    DescentGoButton(
                      onTap: () {
                        Navigator.of(context).pop();
                        widget.onGo!(picked);
                      },
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
