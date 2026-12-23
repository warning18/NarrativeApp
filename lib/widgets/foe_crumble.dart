import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../theme/motion.dart';

/// A beaten boss's figure coming apart: its pixels leave from the top down
/// and rise as small motes that fade, until nothing is left. Played once, in
/// about 1.4 s, over the sprite's own pixels (no new picture): no slash, no
/// rays. With [still] (FAST, reduced motion) it is the last frame, nothing.
class FoeCrumble extends StatefulWidget {
  const FoeCrumble({
    super.key,
    required this.image,
    required this.src,
    required this.size,
    this.still = false,
    this.cell = 2,
  });

  final ui.Image image;

  /// The sprite's first frame inside [image].
  final Rect src;
  final Size size;
  final bool still;

  /// The source pixels each mote carries, per side.
  final int cell;

  @override
  State<FoeCrumble> createState() => _FoeCrumbleState();
}

class _FoeCrumbleState extends State<FoeCrumble>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: Motion.slow * 3.5, value: widget.still ? 1 : 0);

  @override
  void initState() {
    super.initState();
    if (!widget.still) _c.forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox.fromSize(
      size: widget.size,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) => _c.value >= 1
            ? const SizedBox.shrink()
            : CustomPaint(
                key: const Key('foe_crumble'),
                painter: _CrumblePainter(
                    widget.image, widget.src, widget.cell, _c.value)),
      ),
    );
  }
}

class _CrumblePainter extends CustomPainter {
  _CrumblePainter(this.image, this.src, this.cell, this.t);

  final ui.Image image;
  final Rect src;
  final int cell;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final cols = (src.width / cell).ceil();
    final rows = (src.height / cell).ceil();
    final w = size.width / cols;
    final h = size.height / rows;
    final paint = Paint()..filterQuality = FilterQuality.none;
    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        final hash = ((r * 73856093) ^ (c * 19349663)) & 0xffff;
        final noise = hash / 0xffff;
        // The top lets go first; each pixel has its own moment.
        final leaves = (r / rows) * .5 + noise * .3;
        final dst = Rect.fromLTWH(c * w, r * h, w + .5, h + .5);
        final from = Rect.fromLTWH(
            src.left + c * cell, src.top + r * cell, cell * 1.0, cell * 1.0);
        if (t < leaves) {
          canvas.drawImageRect(image, from, dst, paint);
          continue;
        }
        final u = ((t - leaves) / .4).clamp(0.0, 1.0);
        if (u >= 1) continue;
        // A mote: rises, drifts, fades.
        final rise = 26 * Curves.easeOut.transform(u);
        final drift = (noise - .5) * 14 * u;
        paint.color = Colors.white.withValues(alpha: 1 - u);
        canvas.drawImageRect(image, from,
            dst.shift(Offset(drift, -rise - math.sin(u * math.pi) * 3)), paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _CrumblePainter old) => old.t != t;
}
