// The Tower's moving skies (v2.10.53, UX-2): a storm (rain slanted by wind
// gusts, a rare soft flash of lightning) and the sparks of a run's Heat. Both
// are drawn by one painter each over the whole screen, never over a tap
// (IgnorePointer), on a ticker that stops when the screen is gone. Under
// reduce motion nothing moves: the storm shows still rain and no flash, the
// embers a few still sparks.
import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../theme/palette.dart';
import '../../../data/climate.dart' show WeatherKind;
import 'ink_frame_time.dart';
import 'ink_palette.dart';

/// How lit the screen is by lightning now, 0 to 1: the layer sets it; the
/// figures read it and stand as silhouettes while it is high.
final ValueNotifier<double> towerFlash = ValueNotifier<double>(0);

/// How hard the wind gusts now, 0 to 1: the pieces shake a little with it.
final ValueNotifier<double> towerGust = ValueNotifier<double>(0);

/// The lightning of a storm at [t] seconds: the flash times are seeded, the
/// first between 8 and 16 s, then one every 24 to 48 s (never under 20 s, a
/// soft single pulse, no strobe). Returns the flash level, 0 to 1.
double towerLightningAt(double t, {int seed = 1}) {
  final r = math.Random(seed);
  var at = 8 + r.nextDouble() * 8;
  while (at + 1 < t) {
    at += 24 + r.nextDouble() * 24;
  }
  final dt = t - at;
  if (dt < 0 || dt > 1) return 0;
  return dt < 0.06 ? dt / 0.06 : math.exp(-(dt - 0.06) / 0.16);
}

/// The wind of a storm at [t] seconds, 0 (a breeze) to 1 (a gust).
double towerGustAt(double t) {
  final g = math.sin(t * 0.55) * math.sin(t * 0.21 + 1.3);
  return (0.15 + 0.85 * math.max(0.0, g)).clamp(0.0, 1.0);
}

/// Rain driven by wind, over the whole screen, with the lightning.
class InkStormLayer extends StatefulWidget {
  const InkStormLayer({
    super.key,
    this.seed = 1,
    this.startAt = 0,
    this.sand = false,
    this.intensity = 1,
  });

  final int seed;

  /// How far the storm has built (0 to 1): the wind's shake grows with it, and
  /// the lightning waits until it is nearly full.
  final double intensity;

  /// A sandstorm: sand blown sideways in yellow-grey streaks, the same gusts,
  /// no lightning.
  final bool sand;

  /// Seconds into the storm to start at (pictures).
  final double startAt;

  @override
  State<InkStormLayer> createState() => _InkStormLayerState();
}

class _InkStormLayerState extends State<InkStormLayer>
    with InkFrameTime<InkStormLayer> {
  @override
  double get frameStartAt => widget.startAt;

  @override
  void onFrame(double t) {
    if (!widget.sand && widget.intensity > 0.7) {
      final flash = towerLightningAt(t, seed: widget.seed);
      if ((flash - towerFlash.value).abs() > 0.01) towerFlash.value = flash;
    }
    final gust = towerGustAt(t) * widget.intensity;
    if ((gust - towerGust.value).abs() > 0.03) towerGust.value = gust;
  }

  @override
  void dispose() {
    // Not now: the tree is locked while an element unmounts, and the
    // listeners below must not be asked to rebuild.
    scheduleMicrotask(() {
      towerFlash.value = 0;
      towerGust.value = 0;
    });
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: RepaintBoundary(
          child: CustomPaint(
            key: Key(widget.sand ? 'tower_sandstorm' : 'tower_storm'),
            size: Size.infinite,
            painter: _StormPainter(
              time,
              widget.seed,
              frameReduce ?? false,
              widget.sand,
            ),
          ),
        ),
      );
}

class _StormPainter extends CustomPainter {
  _StormPainter(this.time, this.seed, this.still, this.sand)
      : super(repaint: time);

  final ValueNotifier<double> time;
  final int seed;
  final bool still;
  final bool sand;

  static const int _drops = 110;

  /// The drops' constants, drawn once per seed (x, speed, length, phase, far).
  static final Map<int, Float64List> _tables = {};

  static Float64List _table(int seed) => _tables.putIfAbsent(seed, () {
        final r = math.Random(seed);
        final t = Float64List(_drops * 5);
        for (var i = 0; i < _drops; i++) {
          t[i * 5] = r.nextDouble();
          t[i * 5 + 1] = 760 + r.nextDouble() * 420;
          t[i * 5 + 2] = 12 + r.nextDouble() * 12;
          t[i * 5 + 3] = r.nextDouble();
          t[i * 5 + 4] = r.nextDouble() < 0.4 ? 1 : 0;
        }
        return t;
      });

  static final Paint _near = Paint()
    ..strokeCap = StrokeCap.butt
    ..isAntiAlias = false
    ..strokeWidth = 2
    ..color = inkGrey.withValues(alpha: 0.7);
  static final Paint _far = Paint()
    ..strokeCap = StrokeCap.butt
    ..isAntiAlias = false
    ..strokeWidth = 1
    ..color = inkSlate.withValues(alpha: 0.5);

  static final Paint _sandNear = Paint()
    ..strokeCap = StrokeCap.butt
    ..isAntiAlias = false
    ..strokeWidth = 2
    ..color = inkSand.withValues(alpha: 0.7);
  static final Paint _sandFar = Paint()
    ..strokeCap = StrokeCap.butt
    ..isAntiAlias = false
    ..strokeWidth = 1
    ..color = inkSand.withValues(alpha: 0.4);

  /// The sand: streaks blown nearly flat (a little downward), faster and
  /// longer in a gust.
  void _paintSand(Canvas canvas, Size size, double t, double gust) {
    final tb = _table(seed);
    final w = size.width, h = size.height;
    final wind = 1.1 + 1.4 * gust;
    for (var i = 0; i < _drops; i++) {
      final speed = tb[i * 5 + 1] * 0.9 * wind;
      final len = tb[i * 5 + 2] * (1.3 + 1.2 * gust);
      final span = w + len * 2;
      final x = ((t * speed + tb[i * 5 + 3] * span) % span) - len;
      final y = (tb[i * 5] * h + 0.12 * x) % h;
      canvas.drawLine(
        Offset(x, y),
        Offset(x + len, y + 0.12 * len),
        tb[i * 5 + 4] == 1 ? _sandFar : _sandNear,
      );
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final t = still ? 0.0 : time.value;
    final gust = still ? 0.3 : towerGustAt(t);
    if (sand) {
      _paintSand(canvas, size, t, gust);
      return;
    }
    final slant = 0.25 + 0.95 * gust;
    final tb = _table(seed);
    final w = size.width, h = size.height;
    for (var i = 0; i < _drops; i++) {
      final speed = tb[i * 5 + 1];
      final len = tb[i * 5 + 2];
      final span = h + len * 2;
      final y = ((t * speed + tb[i * 5 + 3] * span) % span) - len;
      final x = (tb[i * 5] * w + slant * y) % w;
      canvas.drawLine(
        Offset(x, y),
        Offset(x + slant * len, y + len),
        tb[i * 5 + 4] == 1 ? _far : _near,
      );
    }
    final flash = still ? 0.0 : towerLightningAt(t, seed: seed);
    if (flash > 0.005) {
      canvas.drawRect(
        Offset.zero & size,
        Paint()..color = inkPaper.withValues(alpha: 0.34 * flash),
      );
    }
  }

  @override
  bool shouldRepaint(_StormPainter old) =>
      old.seed != seed || old.still != still || old.sand != sand;
}

/// Sparks rising from the bottom of the screen: [count] of them (the Heat's).
class InkEmberLayer extends StatefulWidget {
  const InkEmberLayer({super.key, required this.count, this.startAt = 0});

  final int count;
  final double startAt;

  @override
  State<InkEmberLayer> createState() => _InkEmberLayerState();
}

class _InkEmberLayerState extends State<InkEmberLayer>
    with InkFrameTime<InkEmberLayer> {
  @override
  double get frameStartAt => widget.startAt;

  @override
  double get frameMinStep => 0.03;

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: RepaintBoundary(
          child: CustomPaint(
            key: const Key('tower_embers'),
            size: Size.infinite,
            painter: _EmberPainter(time, widget.count, frameReduce ?? false),
          ),
        ),
      );
}

class _EmberPainter extends CustomPainter {
  _EmberPainter(this.time, this.count, this.still) : super(repaint: time);

  final ValueNotifier<double> time;
  final int count;
  final bool still;

  /// The sparks' constants, drawn once per count (x, speed, phase, side).
  static final Map<int, Float64List> _tables = {};

  static Float64List _table(int count) => _tables.putIfAbsent(count, () {
        final r = math.Random(count * 31 + 5);
        final t = Float64List(count * 4);
        for (var i = 0; i < count; i++) {
          t[i * 4] = r.nextDouble();
          t[i * 4 + 1] = 26 + r.nextDouble() * 44;
          t[i * 4 + 2] = r.nextDouble();
          t[i * 4 + 3] = (2 + r.nextInt(2)).toDouble();
        }
        return t;
      });

  static final List<Color> _colours = [
    Palette.emberDark,
    Palette.goldDark,
    Palette.crackEmber,
  ];
  static final Paint _paint = Paint()..isAntiAlias = false;

  @override
  void paint(Canvas canvas, Size size) {
    final t = still ? 0.0 : time.value;
    final n = still ? math.min(count, 4) : count;
    final tb = _table(count);
    final w = size.width, h = size.height;
    final reach = h * 0.85;
    for (var i = 0; i < n; i++) {
      final x0 = tb[i * 4];
      final speed = tb[i * 4 + 1];
      final phase = tb[i * 4 + 2];
      final side = tb[i * 4 + 3];
      final rise = still ? phase * reach : (t * speed + phase * reach) % reach;
      final fade = (1 - rise / reach).clamp(0.0, 1.0);
      final sway = still ? 0.0 : math.sin(t * 1.3 + phase * 6.2832) * 9;
      // A pixel grid: the sparks stand on whole pixels, like the art.
      final x = ((x0 * w + sway) / 2).floorToDouble() * 2;
      final y = h - (rise / 2).floorToDouble() * 2;
      _paint.color = _colours[i % _colours.length].withValues(
        alpha: 0.4 + 0.6 * fade,
      );
      canvas.drawRect(Rect.fromLTWH(x, y, side * 2, side * 2), _paint);
    }
  }

  @override
  bool shouldRepaint(_EmberPainter old) =>
      old.count != count || old.still != still;
}

/// A light fall over the whole screen for a sky with no storm (v2.10.53): a
/// drizzle for rain, slow flakes for ash, drifting motes for dust. The pieces'
/// own caps and wet stay as they were; this only shows the weather between
/// them. Off under reduce motion (the caps' fixed level still shows it).
class InkDriftLayer extends StatefulWidget {
  const InkDriftLayer({super.key, required this.kind, this.startAt = 0});

  final WeatherKind kind;
  final double startAt;

  @override
  State<InkDriftLayer> createState() => _InkDriftLayerState();
}

class _InkDriftLayerState extends State<InkDriftLayer>
    with InkFrameTime<InkDriftLayer> {
  @override
  double get frameStartAt => widget.startAt;

  // Rain falls fast and needs every tick; ash and dust drift slowly.
  @override
  double get frameMinStep => widget.kind == WeatherKind.rain ? 0 : 0.03;

  @override
  Widget build(BuildContext context) => (frameReduce ?? false)
      ? const SizedBox.shrink()
      : IgnorePointer(
          child: RepaintBoundary(
            child: CustomPaint(
              key: Key('tower_drift_${widget.kind.name}'),
              size: Size.infinite,
              painter: _DriftPainter(time, widget.kind),
            ),
          ),
        );
}

/// How many motes the dust drift holds.
const int _dustCount = 200;

class _DriftPainter extends CustomPainter {
  _DriftPainter(this.time, this.kind) : super(repaint: time);

  final ValueNotifier<double> time;
  final WeatherKind kind;

  /// The motes' constants, drawn once per kind: five numbers each (rain: x,
  /// speed, length, phase; ash: x, speed, phase, size, alpha; dust: y, speed,
  /// phase, alpha).
  static final Map<WeatherKind, Float64List> _tables = {};

  static Float64List _table(WeatherKind kind) => _tables.putIfAbsent(kind, () {
        final r = math.Random(kind.index * 17 + 3);
        switch (kind) {
          case WeatherKind.rain:
            final t = Float64List(48 * 5);
            for (var i = 0; i < 48; i++) {
              t[i * 5] = r.nextDouble();
              t[i * 5 + 1] = 620 + r.nextDouble() * 300;
              t[i * 5 + 2] = 9 + r.nextDouble() * 8;
              t[i * 5 + 3] = r.nextDouble();
            }
            return t;
          case WeatherKind.ash:
            final t = Float64List(56 * 5);
            for (var i = 0; i < 56; i++) {
              t[i * 5] = r.nextDouble();
              t[i * 5 + 1] = 16 + r.nextDouble() * 24;
              t[i * 5 + 2] = r.nextDouble();
              t[i * 5 + 3] = r.nextBool() ? 2 : 3;
              t[i * 5 + 4] = 0.35 + 0.4 * r.nextDouble();
            }
            return t;
          default:
            // Dust: a thick haze of sand motes, 2 to 4 px, some streaked by
            // the wind (the user: "a thicker, clearly visible dust drift").
            final t = Float64List(_dustCount * 5);
            for (var i = 0; i < _dustCount; i++) {
              t[i * 5] = r.nextDouble();
              t[i * 5 + 1] = 16 + r.nextDouble() * 34;
              t[i * 5 + 2] = r.nextDouble();
              t[i * 5 + 3] = 0.3 + 0.45 * r.nextDouble();
              t[i * 5 + 4] =
                  2.0 + 2 * r.nextInt(2) + (r.nextInt(5) == 0 ? 2 : 0);
            }
            return t;
        }
      });

  static final Paint _rain = Paint()
    ..isAntiAlias = false
    ..strokeWidth = 1
    ..color = inkGrey.withValues(alpha: 0.5);
  static final Paint _paint = Paint()..isAntiAlias = false;

  @override
  void paint(Canvas canvas, Size size) {
    final t = time.value;
    final w = size.width, h = size.height;
    final tb = _table(kind);
    switch (kind) {
      case WeatherKind.rain:
        for (var i = 0; i < 48; i++) {
          final len = tb[i * 5 + 2];
          final span = h + len * 2;
          final y = ((t * tb[i * 5 + 1] + tb[i * 5 + 3] * span) % span) - len;
          final x = (tb[i * 5] * w + 0.2 * y) % w;
          canvas.drawLine(Offset(x, y), Offset(x + 0.2 * len, y + len), _rain);
        }
      case WeatherKind.ash:
        for (var i = 0; i < 56; i++) {
          final phase = tb[i * 5 + 2];
          final y = (t * tb[i * 5 + 1] + phase * h) % h;
          final x = tb[i * 5] * w + math.sin(t * 0.8 + phase * 6.2832) * 14;
          final s = tb[i * 5 + 3];
          _paint.color = (i % 5 == 0 ? inkPaper : inkGrey).withValues(
            alpha: tb[i * 5 + 4],
          );
          canvas.drawRect(
            Rect.fromLTWH(
              (x / 2).floorToDouble() * 2,
              (y / 2).floorToDouble() * 2,
              s,
              s,
            ),
            _paint,
          );
        }
      default:
        for (var i = 0; i < _dustCount; i++) {
          final phase = tb[i * 5 + 2];
          final x = (t * tb[i * 5 + 1] + phase * w) % w;
          final y = tb[i * 5] * h + math.sin(t * 0.6 + phase * 6.2832) * 8;
          final side = tb[i * 5 + 4];
          _paint.color = (i % 3 == 0 ? inkGrey : inkSand).withValues(
            alpha: tb[i * 5 + 3],
          );
          // The bigger motes are streaked sideways, like blown grit.
          canvas.drawRect(
            Rect.fromLTWH(
              (x / 2).floorToDouble() * 2,
              (y / 2).floorToDouble() * 2,
              side > 4 ? side * 2 : side,
              side > 4 ? 2 : side,
            ),
            _paint,
          );
        }
    }
  }

  @override
  bool shouldRepaint(_DriftPainter old) => old.kind != kind;
}
