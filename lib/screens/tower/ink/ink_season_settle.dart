// A season settles on the pieces (UX-2): over time a few leaves rest on a
// panel's top edge in autumn, a petal or two in spring, and frost creeps in at
// the corners in winter. Summer leaves do not settle. A tap on the piece
// knocks the leaves and petals off (the same tap as the weather's caps); they
// come back slowly from nothing. Never a pile (3 leaves, 2 petals at most),
// and always above or at the border, never over the label.
//
// One painter per piece, repainted by the scope's half-second clock; under
// reduce motion a fixed state (2 leaves, 1 petal, half the frost).
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'ink_seasons.dart';
import 'ink_seed.dart';
import 'ink_weather.dart';

/// Whether [season] settles on the pieces (summer's fresh leaves do not).
bool inkSeasonSettles(TowerSeason season) => season != TowerSeason.summer;

/// The seconds after which each resting leaf or petal appears.
const List<double> _leafAt = [8, 22, 40];
const List<double> _petalAt = [10, 30];

/// The seconds frost takes to reach its full reach.
const double _frostSeconds = 90;

/// The narrowest piece that wears a season: a panel or a button, not a tick of
/// the floor ladder or a small tag (those would make a pile).
const double inkSettleMinWidth = 96;

/// How many of the leaves or petals this piece wears: 1 to [most], by its seed
/// (a screen of panels does not all wear the full number).
int inkSettleMost(InkSeed seed, int most) => 1 + seed.n % most;

/// The sprites a season rests (the first ones are the likeliest).
const Map<TowerSeason, List<String>> _restSprites = {
  TowerSeason.autumn: ['leaf1', 'leaf2', 'leaf3', 'a_ginkgo', 'a_elm'],
  TowerSeason.spring: ['petal', 'sakura2', 'sakura3'],
};

class InkSeasonSettle extends StatefulWidget {
  const InkSeasonSettle({
    super.key,
    required this.clock,
    required this.season,
    required this.seed,
    required this.child,
  });

  final InkWeatherClock clock;
  final TowerSeason season;
  final InkSeed seed;
  final Widget child;

  @override
  State<InkSeasonSettle> createState() => InkSeasonSettleState();
}

class InkSeasonSettleState extends State<InkSeasonSettle>
    with SingleTickerProviderStateMixin {
  double _baseline = 0;
  AnimationController? _knock;
  Map<String, ui.Image> _images = const {};

  /// Whether a knock is under way.
  bool get knocking => _knock != null;

  /// How many leaves or petals rest now (what the tests read).
  int get resting => math.min(
        settledCount(widget.season, _seconds, widget.clock),
        inkSettleMost(widget.seed, widget.season == TowerSeason.autumn ? 3 : 2),
      );

  double get _seconds => widget.clock.seconds.value - _baseline;

  @override
  void initState() {
    super.initState();
    _baseline = widget.clock.seconds.value;
    _load();
  }

  @override
  void didUpdateWidget(InkSeasonSettle oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.season != widget.season) {
      _images = const {};
      _load();
    }
  }

  Future<void> _load() async {
    final names = _restSprites[widget.season];
    if (names == null) return;
    final out = <String, ui.Image>{};
    await Future.wait([
      for (final n in names) InkSeasonSprites.load(n).then((i) => out[n] = i),
    ]);
    if (mounted) setState(() => _images = out);
  }

  void _knocked() {
    final c = widget.clock;
    if (widget.season == TowerSeason.winter ||
        c.reduceMotion ||
        _knock != null ||
        resting == 0) {
      return;
    }
    final ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
    _knock = ctrl;
    ctrl.addStatusListener((s) {
      if (s == AnimationStatus.completed) {
        // They come back from nothing, at the clock's time of the knock.
        _baseline = c.seconds.value;
        ctrl.dispose();
        _knock = null;
        if (mounted) setState(() {});
      }
    });
    setState(() {});
    ctrl.forward();
  }

  @override
  void dispose() {
    _knock?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final clock = widget.clock;
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => _knocked(),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // What settles is painted behind the piece's body (QA's season guard):
          // the frost lays no ink on a control or its words.
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _SettlePainter(
                  season: widget.season,
                  seed: widget.seed,
                  images: _images,
                  seconds: () => _seconds,
                  reduce: clock.reduceMotion,
                  knock: () => _knock?.value ?? 0,
                  repaint: Listenable.merge([
                    clock.seconds,
                    if (_knock != null) _knock!,
                  ]),
                ),
              ),
            ),
          ),
          widget.child,
        ],
      ),
    );
  }
}

/// How many leaves or petals rest [seconds] after the start (frost: 0).
int settledCount(TowerSeason season, double seconds, InkWeatherClock clock) {
  final times = switch (season) {
    TowerSeason.autumn => _leafAt,
    TowerSeason.spring => _petalAt,
    _ => const <double>[],
  };
  if (clock.reduceMotion) {
    return times.isEmpty ? 0 : (times.length == 3 ? 2 : 1);
  }
  return times.where((t) => seconds >= t).length;
}

class _SettlePainter extends CustomPainter {
  _SettlePainter({
    required this.season,
    required this.seed,
    required this.images,
    required this.seconds,
    required this.reduce,
    required this.knock,
    required Listenable repaint,
  }) : super(repaint: repaint);

  final TowerSeason season;
  final InkSeed seed;
  final Map<String, ui.Image> images;
  final double Function() seconds;
  final bool reduce;
  final double Function() knock;

  static final Paint _sprite = Paint()
    ..filterQuality = FilterQuality.none
    ..isAntiAlias = false;
  static final Paint _px = Paint()..isAntiAlias = false;

  @override
  void paint(Canvas canvas, Size s) {
    if (s.width < inkSettleMinWidth) return;
    if (season == TowerSeason.winter) {
      _frost(canvas, s);
      return;
    }
    // No leaf or petal rests on a piece any more (the Manager's rule of 6
    // December 2026: a resting leaf on a button reaches over the control
    // above it; the season's fall passes behind the screen instead,
    // tower_backdrop.dart). The frost stays.
    return;
    // ignore: dead_code
    final names = _restSprites[season];
    if (names == null || images.length < names.length) return;
    final times = season == TowerSeason.autumn ? _leafAt : _petalAt;
    final t = seconds();
    final k = knock();
    final r = math.Random(seed.n * 131 + season.index);
    final most = inkSettleMost(seed, times.length);
    for (var i = 0; i < times.length; i++) {
      // The draws stay in step whether or not the piece is shown yet.
      final img = images[names[r.nextInt(names.length)]]!;
      final x = (0.12 + 0.76 * r.nextDouble()) * s.width;
      final angle = (r.nextDouble() - 0.5) * 1.1;
      final shown = reduce ? i < (times.length == 3 ? 2 : 1) : t >= times[i];
      if (!shown || i >= most) continue;
      // A step of drop in the half second after it lands.
      final since = reduce ? 9.0 : t - times[i];
      final drop = since < 0.5 ? -7.0 : 0.0;
      canvas.save();
      canvas.translate(x, -img.height * 0.6 + 1 + drop - k * 22);
      canvas.rotate(angle + k * 1.2);
      canvas.scale(1.5);
      canvas.drawImage(
        img,
        Offset(-img.width / 2, -img.height / 2),
        _sprite..color = Color.fromRGBO(255, 255, 255, (1 - k).clamp(0.0, 1.0)),
      );
      canvas.restore();
    }
  }

  /// Frost creeping in at the four corners: thin pixel runs along both edges
  /// and a few short diagonal twigs, white-blue, never more than 19 px in.
  void _frost(Canvas canvas, Size s) {
    final level = reduce
        ? 0.5
        : (0.12 + 0.88 * (seconds() / _frostSeconds)).clamp(0.12, 1.0);
    final reach = 19 * level;
    if (reach < 1.5) return;
    final r = math.Random(seed.n * 17 + 5);
    const body = Color(0xFFD2E6F6);
    const tip = Colors.white;
    for (var c = 0; c < 4; c++) {
      final sx = c.isEven ? 1.0 : -1.0;
      final sy = c < 2 ? 1.0 : -1.0;
      final ox = c.isEven ? 1.0 : s.width - 1;
      final oy = c < 2 ? 1.0 : s.height - 1;
      void dot(double dx, double dy, Color col, double a) {
        _px.color = col.withValues(alpha: a);
        canvas.drawRect(
          Rect.fromLTWH(
            ox + sx * dx - (sx < 0 ? 1.5 : 0),
            oy + sy * dy - (sy < 0 ? 1.5 : 0),
            1.5,
            1.5,
          ),
          _px,
        );
      }

      // The two edges: a run of dots with gaps, thinning outward.
      final runX = reach * (0.8 + 0.4 * r.nextDouble());
      final runY = reach * (0.8 + 0.4 * r.nextDouble());
      for (var d = 0.0; d < runX; d += 2) {
        if (r.nextDouble() < 0.18) continue;
        dot(d, 0, body, 0.95 - 0.4 * d / runX);
      }
      for (var d = 2.0; d < runY; d += 2) {
        if (r.nextDouble() < 0.18) continue;
        dot(0, d, body, 0.95 - 0.4 * d / runY);
      }
      // Twigs: diagonals from the edges into the panel, ending in a bright dot.
      for (var tw = 0; tw < 4; tw++) {
        final from = 3 + tw * 4.5 + r.nextDouble() * 2;
        final len =
            (reach * 0.55 * (0.6 + 0.6 * r.nextDouble())).floorToDouble();
        if (len < 2 || from > reach) continue;
        final onX = tw.isEven;
        for (var d = 1.0; d <= len; d += 1.5) {
          dot(
            onX ? from + d : d,
            onX ? d : from + d,
            body,
            0.85 - 0.35 * d / len,
          );
        }
        dot(onX ? from + len : len, onX ? len : from + len, tip, 0.95);
      }
      dot(0, 0, tip, 1);
      dot(2, 2, tip, 0.9);
    }
  }

  @override
  bool shouldRepaint(_SettlePainter old) =>
      old.season != season || old.images != images || old.reduce != reduce;
}
