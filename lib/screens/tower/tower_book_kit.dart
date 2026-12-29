// The hero's book (2.10.556, the user's pick B1 of 29 December 2026): the
// panel of the Tower and the Descent as a vellum codex page, in the print
// cards' family (tower_print_card.dart): index tabs with pixel corners, a
// worn page, each thing on its own shape in its rarity's colour, its dots,
// one number and its word. The pieces every tab shares.

import 'package:flutter/material.dart';

import '../../theme/icon_sizes.dart';
import 'ink/ink_palette.dart';
import 'tower_print_card.dart';

/// The page's vellum and ink (the print cards').
const Color towerBookPaper = towerPrintPaper;
const Color towerBookInk = towerPrintInk;

/// A row's thin rule.
const Color towerBookRule = Color(0x332B2320);

/// The book's type: Spectral, as on the print cards.
TextStyle towerBookType(
  double size,
  Color color, {
  FontWeight weight = FontWeight.w500,
  double spacing = 0,
}) =>
    TextStyle(
      fontFamily: 'Spectral',
      fontSize: size,
      fontWeight: weight,
      letterSpacing: spacing,
      height: 1.1,
      color: color,
      decoration: TextDecoration.none,
    );

/// The rarity's dots: their count is the rarity, as on the print card.
class TowerBookDots extends StatelessWidget {
  const TowerBookDots(this.rarity, {super.key, this.size = 6});

  final int rarity;
  final double size;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i <= rarity.clamp(0, 4); i++)
            Container(
              width: size,
              height: size,
              margin: const EdgeInsets.only(right: 3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: towerPrintRarityColor(rarity),
              ),
            ),
        ],
      );
}

/// The red wax disc with a number (a die's face).
class TowerBookSeal extends StatelessWidget {
  const TowerBookSeal(this.text, {super.key, this.size = 22});

  final String text;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: inkRed,
          shape: BoxShape.circle,
          border: Border.all(color: inkRedDeep, width: 2),
        ),
        child: Text(
          text,
          style: towerBookType(size * 0.55, inkPaper, weight: FontWeight.w700),
        ),
      );
}

/// A big number with its word under it, at a row's right.
class TowerBookNumber extends StatelessWidget {
  const TowerBookNumber(
    this.value,
    this.word, {
    super.key,
    this.width = 66,
    this.red = false,
  });

  final String value, word;
  final double width;
  final bool red;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: width,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                maxLines: 1,
                style: towerBookType(
                  28,
                  red ? inkRed : towerBookInk,
                  weight: FontWeight.w700,
                ),
              ),
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                word,
                maxLines: 1,
                style: towerBookType(13, towerBookInk.withValues(alpha: 0.7)),
              ),
            ),
          ],
        ),
      );
}

/// Where each shape's ink lies on its 216 x 400 card (its alpha's box).
const Map<TowerPrintShape, (double, double, double, double)> _shapeBox = {
  TowerPrintShape.waveArc: (6, 56, 169, 222),
  TowerPrintShape.waveSpray: (54, 87, 210, 241),
  TowerPrintShape.inkCircle: (30, 60, 194, 222),
  TowerPrintShape.inkSweep: (20, 118, 188, 176),
  TowerPrintShape.waveMoon: (14, 52, 202, 238),
  TowerPrintShape.waveCurl: (30, 52, 198, 223),
  TowerPrintShape.inkDrop: (70, 56, 210, 233),
  TowerPrintShape.tongaPlanes: (86, 62, 210, 237),
  TowerPrintShape.tongaBand: (6, 100, 168, 234),
};

/// [child] centred on [shape], drawn in rarity [rarity]'s colours at
/// [scale] of its card (never stretched), its ink centred in the box and
/// cropped by it.
class TowerBookOnShape extends StatelessWidget {
  const TowerBookOnShape({
    super.key,
    required this.shape,
    required this.rarity,
    required this.child,
    this.scale = 0.4,
  });

  final TowerPrintShape shape;
  final int rarity;
  final Widget child;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final (l, t, r, b) = _shapeBox[shape]!;
    final cx = (l + r) / 2 * scale, cy = (t + b) / 2 * scale;
    return LayoutBuilder(
      builder: (context, c) {
        final w = c.maxWidth, h = c.maxHeight;
        return ClipRect(
          child: Stack(
            children: [
              Positioned(
                left: (w / 2 - cx).roundToDouble(),
                top: (h / 2 - cy).roundToDouble(),
                width: 216 * scale,
                height: 400 * scale,
                child: Image.asset(
                  shape.asset(rarity),
                  fit: BoxFit.fill,
                  filterQuality: FilterQuality.none,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                ),
              ),
              Center(child: child),
            ],
          ),
        );
      },
    );
  }
}

/// The page: vellum under a black edge, browned toward the edges (a worn
/// page), a thin ink line inside, pixel steps at the lower corners.
class TowerBookPage extends StatelessWidget {
  const TowerBookPage({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    const brown = Color(0x337A5A2A);
    Widget edge(Alignment from, {double? w, double? h}) => IgnorePointer(
          child: Container(
            width: w,
            height: h,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: from,
                end: -from,
                colors: const [brown, Color(0x007A5A2A)],
              ),
            ),
          ),
        );
    return Stack(
      children: [
        Positioned.fill(
          child: Container(
            decoration: const BoxDecoration(
              color: towerBookPaper,
              border: Border(
                left: BorderSide(color: inkBlack, width: 3),
                right: BorderSide(color: inkBlack, width: 3),
                bottom: BorderSide(color: inkBlack, width: 3),
              ),
            ),
          ),
        ),
        Positioned(
          left: 3,
          top: 0,
          bottom: 3,
          child: edge(Alignment.centerLeft, w: 16),
        ),
        Positioned(
          right: 3,
          top: 0,
          bottom: 3,
          child: edge(Alignment.centerRight, w: 16),
        ),
        Positioned(
          left: 3,
          right: 3,
          bottom: 3,
          child: edge(Alignment.bottomCenter, h: 16),
        ),
        Positioned(
          left: 8,
          right: 8,
          top: 6,
          bottom: 8,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: Border.all(color: towerBookInk.withValues(alpha: 0.35)),
              ),
            ),
          ),
        ),
        for (final left in [true, false])
          for (final (dx, dy) in [(0.0, 0.0), (3.0, 0.0), (0.0, 3.0)])
            Positioned(
              left: left ? dx : null,
              right: left ? null : dx,
              bottom: dy,
              child: Container(width: 3, height: 3, color: inkBlack),
            ),
        Positioned.fill(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
            child: child,
          ),
        ),
      ],
    );
  }
}

/// One index tab: a vellum tongue with pixel-stepped top corners and a
/// black edge; the open one is taller and runs into the page.
class TowerBookTab extends StatelessWidget {
  const TowerBookTab({
    super.key,
    required this.sign,
    required this.label,
    required this.open,
    required this.onTap,
  });

  final String sign, label;
  final bool open;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        selected: open,
        label: label,
        excludeSemantics: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: CustomPaint(
            painter: _PixelTab(
              fill: open ? towerBookPaper : const Color(0xFFC2AF8C),
              open: open,
            ),
            child: SizedBox(
              height: open ? 50 : 44,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(4, 4, 4, 2),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      sign,
                      width: 32,
                      height: 32,
                      filterQuality: FilterQuality.none,
                    ),
                    const SizedBox(width: 2),
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          label,
                          maxLines: 1,
                          style: towerBookType(
                            15,
                            open
                                ? towerBookInk
                                : towerBookInk.withValues(alpha: 0.7),
                            weight: open ? FontWeight.w700 : FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}

/// The book's close: a red wax seal with a cross.
class TowerBookClose extends StatelessWidget {
  const TowerBookClose({super.key, required this.onTap, this.label = ''});

  final VoidCallback onTap;
  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: label,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Center(
              child: Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: inkRed,
                  shape: BoxShape.circle,
                  border: Border.all(color: inkRedDeep, width: 3),
                ),
                child: const Icon(Icons.close,
                    color: inkPaper, size: IconSize.s16),
              ),
            ),
          ),
        ),
      );
}

class _PixelTab extends CustomPainter {
  const _PixelTab({required this.fill, required this.open});
  final Color fill;
  final bool open;

  Path _shape(Size s, double i) {
    const st = 3.0;
    return Path()
      ..moveTo(i, s.height)
      ..lineTo(i, 3 * st + i)
      ..lineTo(st + i, 3 * st + i)
      ..lineTo(st + i, 2 * st + i)
      ..lineTo(2 * st + i, 2 * st + i)
      ..lineTo(2 * st + i, st + i)
      ..lineTo(3 * st + i, st + i)
      ..lineTo(3 * st + i, i)
      ..lineTo(s.width - 3 * st - i, i)
      ..lineTo(s.width - 3 * st - i, st + i)
      ..lineTo(s.width - 2 * st - i, st + i)
      ..lineTo(s.width - 2 * st - i, 2 * st + i)
      ..lineTo(s.width - st - i, 2 * st + i)
      ..lineTo(s.width - st - i, 3 * st + i)
      ..lineTo(s.width - i, 3 * st + i)
      ..lineTo(s.width - i, s.height);
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(_shape(size, 0)..close(), Paint()..color = fill);
    final edge = Paint()
      ..color = inkBlack
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawPath(_shape(size, 1.5), edge);
    if (!open) {
      canvas.drawLine(
        Offset(0, size.height - 1.5),
        Offset(size.width, size.height - 1.5),
        edge,
      );
    }
  }

  @override
  bool shouldRepaint(_PixelTab old) => old.fill != fill || old.open != open;
}
