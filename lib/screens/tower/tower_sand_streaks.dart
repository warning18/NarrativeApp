// Blowing sand over the vignette of the dust and the sandstorm (v2.10.273,
// Art's suggestion): thin pale streaks drifting across the picture, drawn by
// code (nearest-neighbour, no blur) so the 192 x 128 plate stays as it is.
// Slow for the dust, thick and quick for the sandstorm. With Reduce Motion
// the streaks stand still, one frame. Which weathers wear them:
// [towerSandStreaksOf].
import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'ink/ink_palette.dart';

/// How many streaks a vignette shows: 0 for a weather with none.
int towerSandStreaksOf(String vignette) => switch (vignette) {
      'dust' => 9,
      'sandstorm' => 28,
      _ => 0,
    };

class TowerSandStreaks extends StatefulWidget {
  const TowerSandStreaks({
    super.key,
    required this.vignette,
    required this.child,
  });

  /// The vignette's name ('dust', 'sandstorm', ...).
  final String vignette;
  final Widget child;

  @override
  State<TowerSandStreaks> createState() => _TowerSandStreaksState();
}

class _TowerSandStreaksState extends State<TowerSandStreaks>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: Duration(
      milliseconds: widget.vignette == 'sandstorm' ? 2600 : 7000,
    ),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (still) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final n = towerSandStreaksOf(widget.vignette);
    if (n == 0) return widget.child;
    return Stack(
      children: [
        widget.child,
        Positioned.fill(
          child: IgnorePointer(
            child: ClipRect(
              child: CustomPaint(
                key: const Key('tower_sand_streaks'),
                painter: _StreakPainter(_c, n, widget.vignette == 'sandstorm'),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _StreakPainter extends CustomPainter {
  _StreakPainter(this.t, this.n, this.storm) : super(repaint: t);

  final Animation<double> t;
  final int n;
  final bool storm;

  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(41);
    final paint = Paint()
      ..isAntiAlias = false
      ..strokeCap = StrokeCap.butt;
    for (var i = 0; i < n; i++) {
      final y = random.nextDouble() * size.height;
      final len = (storm ? 22 : 12) + random.nextDouble() * (storm ? 34 : 18);
      final speed = (storm ? 1.0 : 0.5) + random.nextDouble() * 0.5;
      final phase = random.nextDouble();
      final slope = storm ? 0.18 : 0.05;
      final alpha = (storm ? 0.45 : 0.3) + random.nextDouble() * 0.25;
      final travel = size.width + len * 2;
      final x = ((phase + t.value * speed) % 1.0) * travel - len;
      paint
        ..color = inkSand.withValues(alpha: alpha)
        ..strokeWidth = storm && i.isEven ? 2 : 1;
      canvas.drawLine(Offset(x, y), Offset(x + len, y + len * slope), paint);
    }
  }

  @override
  bool shouldRepaint(_StreakPainter old) => old.n != n || old.storm != storm;
}
