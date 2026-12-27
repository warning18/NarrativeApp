import 'dart:math' as math;

import 'package:flutter/material.dart';

/// A pouch card torn apart down its middle (the user's note on the pouch
/// card, 9 December 2026): a jagged pixel line cracks from the top to the
/// foot, the two halves pull apart left and right with a slight twist and
/// fall. [t] runs 0..1 over the tear; [seed] shapes the line.
///
/// Code-drawn stand-in; Art's painted tear frames replace the halves.
class TowerPouchTear extends StatelessWidget {
  const TowerPouchTear({
    super.key,
    required this.t,
    required this.child,
    this.seed = 0,
  });

  final double t;
  final Widget child;
  final int seed;

  /// The crack runs over the first fifth; the halves part and fall after it.
  static const double _crack = 0.2;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, box) {
          final w = box.maxWidth.isFinite ? box.maxWidth : 100.0;
          final fall = Curves.easeIn.transform(
            ((t - _crack * 0.6) / (1 - _crack * 0.6)).clamp(0.0, 1.0),
          );
          final drop = fall * w * 2.4;
          final apart =
              w * 0.62 * Curves.easeOut.transform(fall.clamp(0.0, 1.0));
          Widget half(int side) => Transform.translate(
                offset: Offset(side * apart, drop),
                child: Transform.rotate(
                  angle: side * 0.34 * fall,
                  alignment: Alignment(side * -0.4, 1),
                  child: ClipPath(
                    clipper: _TearClipper(side, seed, 1),
                    child: Stack(
                      fit: StackFit.passthrough,
                      children: [
                        child,
                        // The cut's dark edge shadow, on this half only.
                        Positioned.fill(
                          child: IgnorePointer(
                            child: CustomPaint(painter: _CutEdgePainter(seed)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
          return Stack(
            clipBehavior: Clip.none,
            children: [
              half(-1),
              half(1),
              // The crack: a bright jagged line growing down the middle.
              if (t < _crack * 1.6)
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: _CrackPainter(
                        seed,
                        (t / _crack).clamp(0.0, 1.0),
                        1 - t / (_crack * 1.6),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      );
}

/// Art's painted cut (9 December), read off the torn frame of its strip: the
/// middle of the dark gap, in art pixels from the card's centre (the card is
/// 122 wide), one value per three rows of its 262.
const List<double> _artCut = [
  -0.4,
  -0.6,
  -0.6,
  1.6,
  1.6,
  -0.4,
  -1.4,
  -0.4,
  -0.4,
  -1.4,
  2.6,
  2.6,
  -2.4,
  -3.4,
  0.6,
  0.6,
  3.6,
  5.6,
  -1.4,
  -2.4,
  -0.4,
  2.6,
  2.6,
  1.6,
  0.6,
  1.6,
  4.6,
  5.6,
  6.6,
  6.6,
  6.6,
  6.6,
  6.6,
  6.6,
  5.6,
  3.6,
  1.6,
  1.6,
  2.6,
  2.6,
  -0.4,
  -3.4,
  -5.4,
  -7.4,
  -7.4,
  -7.4,
  -7.4,
  -7.4,
  -7.4,
  -4.4,
  -5.4,
  -5.4,
  -0.4,
  -0.4,
  -0.4,
  -2.4,
  -1.4,
  -2.4,
  -1.4,
  0.6,
  -0.4,
  -0.4,
  3.6,
  2.6,
  0.6,
  1.6,
  2.6,
  3.6,
  0.6,
  2.6,
  1.6,
  1.6,
  1.6,
  3.6,
  0.6,
  -0.4,
  0.6,
  0.6,
  3.6,
  3.6,
  6.6,
  4.6,
  -0.4,
  -1.4,
  -0.4,
  -0.6,
  -0.5,
  -0.4,
];

/// The torn line's x per step down a card [width] wide: Art's cut, scaled.
List<double> _tearLine(int seed, double width, double height) => [
      for (final v in _artCut) width / 2 + v * width / 122,
    ];

class _TearClipper extends CustomClipper<Path> {
  _TearClipper(this.side, this.seed, this.unused);
  final int side;
  final int seed;
  final int unused;

  @override
  Path getClip(Size size) {
    final xs = _tearLine(seed, size.width, size.height);
    final step = size.height / (xs.length - 1);
    final edge = side < 0 ? 0.0 : size.width;
    final p = Path()..moveTo(edge, 0);
    for (var i = 0; i < xs.length; i++) {
      final y = i * step;
      p.lineTo(xs[i], y);
      if (i < xs.length - 1) p.lineTo(xs[i], y + step);
    }
    p
      ..lineTo(edge, size.height)
      ..close();
    return p;
  }

  @override
  bool shouldReclip(_TearClipper old) => old.side != side || old.seed != seed;
}

class _CrackPainter extends CustomPainter {
  _CrackPainter(this.seed, this.grown, this.opacity);
  final int seed;
  final double grown;
  final double opacity;

  @override
  void paint(Canvas canvas, Size size) {
    final xs = _tearLine(seed, size.width, size.height);
    final step = size.height / (xs.length - 1);
    final reach = size.height * grown;
    final paint = Paint()
      ..color =
          const Color(0xFFF4E8C8).withValues(alpha: opacity.clamp(0.0, 1.0))
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;
    final path = Path()..moveTo(xs[0], 0);
    for (var i = 0; i < xs.length; i++) {
      final y = i * step;
      if (y > reach) break;
      path.lineTo(xs[i], y);
      path.lineTo(xs[i], math.min(y + step, reach));
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_CrackPainter old) =>
      old.grown != grown || old.opacity != opacity;
}

class _CutEdgePainter extends CustomPainter {
  _CutEdgePainter(this.seed);
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    final xs = _tearLine(seed, size.width, size.height);
    final step = size.height / (xs.length - 1);
    final path = Path()..moveTo(xs[0], 0);
    for (var i = 1; i < xs.length; i++) {
      path.lineTo(xs[i], i * step);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFF28283A)
        ..strokeWidth = 3
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(_CutEdgePainter old) => old.seed != seed;
}
