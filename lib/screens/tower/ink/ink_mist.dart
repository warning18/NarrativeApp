// The Tower's fog (v2.10.19x, the user: "remove the fog squares over the
// different buttons, it's too bad"): it is a slow mist of soft bands that
// drifts behind the screen's content, over the floor's picture and under
// every button, card and pill, never over them. The pieces themselves wear no
// veil in fog (ink_weather.dart), so no square of grey lies on a control.
// Under Reduce Motion the mist stands still. A look only.
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../../data/climate.dart' show WeatherKind;
import 'ink_palette.dart';
import 'ink_weather.dart';

class InkMist extends StatefulWidget {
  const InkMist({super.key});

  @override
  State<InkMist> createState() => _InkMistState();
}

class _InkMistState extends State<InkMist> {
  InkWeatherClock? _clock;
  bool _held = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final clock = inkWeatherClockOf(context);
    if (identical(clock, _clock)) return;
    _release();
    _clock = clock;
    if (clock != null && clock.kind == WeatherKind.fog && !clock.reduceMotion) {
      clock.holdFrames();
      _held = true;
    }
  }

  void _release() {
    if (_held) _clock?.releaseFrames();
    _held = false;
  }

  @override
  void dispose() {
    _release();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final clock = _clock;
    if (clock == null || clock.kind != WeatherKind.fog || !clock.active) {
      return const SizedBox.shrink();
    }
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size.infinite,
          painter: _MistPainter(clock.frames, clock.fall, clock.reduceMotion),
        ),
      ),
    );
  }
}

class _MistPainter extends CustomPainter {
  _MistPainter(this.frames, this.fall, this.still) : super(repaint: frames);

  final ValueNotifier<double> frames;
  final double fall;
  final bool still;

  // Where each band lies down the screen (0 to 1), how tall it is, how fast it
  // drifts (px a second, the sign its way) and where it starts.
  static const _bands = <(double, double, double, double)>[
    (0.16, 0.14, 7, 0.1),
    (0.38, 0.18, -5, 0.55),
    (0.60, 0.16, 9, 0.8),
    (0.82, 0.14, -6, 0.3),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final t = still ? 0.0 : frames.value;
    final alpha = 0.09 + 0.07 * fall.clamp(0.0, 1.0);
    for (final (y, hh, speed, phase) in _bands) {
      final w = size.width * 1.1;
      final x = ((phase * size.width + t * speed) % size.width) - w / 2;
      final paint = Paint()
        ..color = inkGrey.withValues(alpha: alpha)
        ..maskFilter = const ui.MaskFilter.blur(ui.BlurStyle.normal, 28);
      final h = size.height * hh;
      for (final dx in [-size.width, 0.0, size.width]) {
        canvas.drawOval(
            Rect.fromCenter(
                center: Offset(x + w / 2 + dx, size.height * y),
                width: w,
                height: h),
            paint);
      }
    }
    // A thin lull along the foot, so the floor seems to stand in it.
    final foot = Paint()
      ..shader = ui.Gradient.linear(
          Offset(0, size.height * 0.8), Offset(0, size.height), [
        inkGrey.withValues(alpha: 0),
        inkGrey.withValues(alpha: alpha * 0.8),
      ]);
    canvas.drawRect(
        Offset(0, size.height * 0.8) & Size(size.width, size.height * 0.2),
        foot);
    assert(math.pi > 0);
  }

  @override
  bool shouldRepaint(_MistPainter old) =>
      old.fall != fall || old.still != still;
}
