// The Tower's moving skies (v2.10.53, UX-2): a storm (rain slanted by wind
// gusts, a rare soft flash of lightning) and the sparks of a run's Heat. Both
// are drawn by one painter each over the whole screen, never over a tap
// (IgnorePointer), on a ticker that stops when the screen is gone. Under
// reduce motion nothing moves: the storm shows still rain and no flash, the
// embers a few still sparks.
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../../theme/palette.dart';
import '../../../data/climate.dart' show WeatherKind;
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
  const InkStormLayer({super.key, this.seed = 1, this.startAt = 0});

  final int seed;

  /// Seconds into the storm to start at (pictures).
  final double startAt;

  @override
  State<InkStormLayer> createState() => _InkStormLayerState();
}

class _InkStormLayerState extends State<InkStormLayer>
    with SingleTickerProviderStateMixin {
  Ticker? _ticker;
  final ValueNotifier<double> _time = ValueNotifier(0);
  bool? _reduce;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduce == _reduce) return;
    _reduce = reduce;
    _ticker?.dispose();
    _ticker = null;
    _time.value = widget.startAt;
    if (!reduce) {
      _ticker = createTicker((e) {
        final t = widget.startAt + e.inMicroseconds / 1e6;
        _time.value = t;
        final flash = towerLightningAt(t, seed: widget.seed);
        if ((flash - towerFlash.value).abs() > 0.01) towerFlash.value = flash;
        final gust = towerGustAt(t);
        if ((gust - towerGust.value).abs() > 0.03) towerGust.value = gust;
      })
        ..start();
    }
  }

  @override
  void dispose() {
    _ticker?.dispose();
    // Not now: the tree is locked while an element unmounts, and the
    // listeners below must not be asked to rebuild.
    scheduleMicrotask(() {
      towerFlash.value = 0;
      towerGust.value = 0;
    });
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: RepaintBoundary(
          child: CustomPaint(
            key: const Key('tower_storm'),
            size: Size.infinite,
            painter: _StormPainter(_time, widget.seed, _reduce ?? false),
          ),
        ),
      );
}

class _StormPainter extends CustomPainter {
  _StormPainter(this.time, this.seed, this.still) : super(repaint: time);

  final ValueNotifier<double> time;
  final int seed;
  final bool still;

  static const int _drops = 110;

  @override
  void paint(Canvas canvas, Size size) {
    final t = still ? 0.0 : time.value;
    final gust = still ? 0.3 : towerGustAt(t);
    final slant = 0.25 + 0.95 * gust;
    final r = math.Random(seed);
    final w = size.width, h = size.height;
    final paint = Paint()
      ..strokeCap = StrokeCap.butt
      ..isAntiAlias = false;
    for (var i = 0; i < _drops; i++) {
      final x0 = r.nextDouble();
      final speed = 760 + r.nextDouble() * 420;
      final len = 12 + r.nextDouble() * 12;
      final phase = r.nextDouble();
      final far = r.nextDouble() < 0.4;
      final span = h + len * 2;
      final y = ((t * speed + phase * span) % span) - len;
      final x = (x0 * w + slant * y) % w;
      paint
        ..strokeWidth = far ? 1 : 2
        ..color = (far ? inkSlate : inkGrey).withValues(alpha: far ? 0.5 : 0.7);
      canvas.drawLine(Offset(x, y), Offset(x + slant * len, y + len), paint);
    }
    final flash = still ? 0.0 : towerLightningAt(t, seed: seed);
    if (flash > 0.005) {
      canvas.drawRect(Offset.zero & size,
          Paint()..color = inkPaper.withValues(alpha: 0.34 * flash));
    }
  }

  @override
  bool shouldRepaint(_StormPainter old) =>
      old.seed != seed || old.still != still;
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
    with SingleTickerProviderStateMixin {
  Ticker? _ticker;
  final ValueNotifier<double> _time = ValueNotifier(0);
  bool? _reduce;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduce == _reduce) return;
    _reduce = reduce;
    _ticker?.dispose();
    _ticker = null;
    _time.value = widget.startAt;
    if (!reduce) {
      _ticker = createTicker(
          (e) => _time.value = widget.startAt + e.inMicroseconds / 1e6)
        ..start();
    }
  }

  @override
  void dispose() {
    _ticker?.dispose();
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: RepaintBoundary(
          child: CustomPaint(
            key: const Key('tower_embers'),
            size: Size.infinite,
            painter: _EmberPainter(_time, widget.count, _reduce ?? false),
          ),
        ),
      );
}

class _EmberPainter extends CustomPainter {
  _EmberPainter(this.time, this.count, this.still) : super(repaint: time);

  final ValueNotifier<double> time;
  final int count;
  final bool still;

  @override
  void paint(Canvas canvas, Size size) {
    final t = still ? 0.0 : time.value;
    final n = still ? math.min(count, 4) : count;
    final r = math.Random(count * 31 + 5);
    final w = size.width, h = size.height;
    final reach = h * 0.85;
    final colours = [Palette.emberDark, Palette.goldDark, Palette.crackEmber];
    final paint = Paint()..isAntiAlias = false;
    for (var i = 0; i < n; i++) {
      final x0 = r.nextDouble();
      final speed = 26 + r.nextDouble() * 44;
      final phase = r.nextDouble();
      final side = 2 + r.nextInt(2);
      final colour = colours[i % colours.length];
      final rise = still ? phase * reach : (t * speed + phase * reach) % reach;
      final fade = (1 - rise / reach).clamp(0.0, 1.0);
      final sway = still ? 0.0 : math.sin(t * 1.3 + phase * 6.2832) * 9;
      // A pixel grid: the sparks stand on whole pixels, like the art.
      final x = ((x0 * w + sway) / 2).floorToDouble() * 2;
      final y = h - (rise / 2).floorToDouble() * 2;
      paint.color = colour.withValues(alpha: 0.4 + 0.6 * fade);
      canvas.drawRect(Rect.fromLTWH(x, y, side * 2.0, side * 2.0), paint);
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
    with SingleTickerProviderStateMixin {
  Ticker? _ticker;
  final ValueNotifier<double> _time = ValueNotifier(0);
  bool? _reduce;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduce == _reduce) return;
    _reduce = reduce;
    _ticker?.dispose();
    _ticker = null;
    _time.value = widget.startAt;
    if (!reduce) {
      _ticker = createTicker(
          (e) => _time.value = widget.startAt + e.inMicroseconds / 1e6)
        ..start();
    }
  }

  @override
  void dispose() {
    _ticker?.dispose();
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => (_reduce ?? false)
      ? const SizedBox.shrink()
      : IgnorePointer(
          child: RepaintBoundary(
            child: CustomPaint(
              key: Key('tower_drift_${widget.kind.name}'),
              size: Size.infinite,
              painter: _DriftPainter(_time, widget.kind),
            ),
          ),
        );
}

class _DriftPainter extends CustomPainter {
  _DriftPainter(this.time, this.kind) : super(repaint: time);

  final ValueNotifier<double> time;
  final WeatherKind kind;

  @override
  void paint(Canvas canvas, Size size) {
    final t = time.value;
    final w = size.width, h = size.height;
    final r = math.Random(kind.index * 17 + 3);
    final paint = Paint()..isAntiAlias = false;
    switch (kind) {
      case WeatherKind.rain:
        for (var i = 0; i < 48; i++) {
          final x0 = r.nextDouble();
          final speed = 620 + r.nextDouble() * 300;
          final len = 9 + r.nextDouble() * 8;
          final span = h + len * 2;
          final y = ((t * speed + r.nextDouble() * span) % span) - len;
          final x = (x0 * w + 0.2 * y) % w;
          paint
            ..strokeWidth = 1
            ..color = inkGrey.withValues(alpha: 0.5);
          canvas.drawLine(Offset(x, y), Offset(x + 0.2 * len, y + len), paint);
        }
      case WeatherKind.ash:
        for (var i = 0; i < 56; i++) {
          final x0 = r.nextDouble();
          final speed = 16 + r.nextDouble() * 24;
          final phase = r.nextDouble();
          final y = (t * speed + phase * h) % h;
          final x = x0 * w + math.sin(t * 0.8 + phase * 6.2832) * 14;
          final s = r.nextBool() ? 2.0 : 3.0;
          paint.color = (i % 5 == 0 ? inkPaper : inkGrey)
              .withValues(alpha: 0.35 + 0.4 * r.nextDouble());
          canvas.drawRect(
              Rect.fromLTWH((x / 2).floorToDouble() * 2,
                  (y / 2).floorToDouble() * 2, s, s),
              paint);
        }
      default:
        for (var i = 0; i < 40; i++) {
          final y0 = r.nextDouble();
          final speed = 14 + r.nextDouble() * 26;
          final phase = r.nextDouble();
          final x = (t * speed + phase * w) % w;
          final y = y0 * h + math.sin(t * 0.6 + phase * 6.2832) * 8;
          paint.color = inkGrey.withValues(alpha: 0.25 + 0.2 * r.nextDouble());
          canvas.drawRect(
              Rect.fromLTWH((x / 2).floorToDouble() * 2,
                  (y / 2).floorToDouble() * 2, 2, 2),
              paint);
        }
    }
  }

  @override
  bool shouldRepaint(_DriftPainter old) => old.kind != kind;
}
