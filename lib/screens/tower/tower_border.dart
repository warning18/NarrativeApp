// The Tower's screen border (UX-2, the user's pick of 6 December 2026: Art's
// thin ruins border, v5): a frame of old stone round the screen, four corners
// (40 x 40 art px, a slab with a carved column drum) and four edges that
// repeat their 96 px tile along each side, drawn at x2 with the nearest
// pixel. It lies over the picture and under every control and text (the
// backdrop draws it before the screen's pieces), so nothing is ever hidden by
// it; the centre is clear. A look only.
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Logical px of one art pixel of the border.
const double towerBorderPixel = 2;

/// The border's pieces (assets/visuals/tower_border/), decoded once.
class TowerBorderImages {
  TowerBorderImages._();

  static const names = [
    'corner_tl',
    'corner_tr',
    'corner_bl',
    'corner_br',
    'edge_top',
    'edge_bottom',
    'edge_left',
    'edge_right',
  ];

  static final Map<String, ui.Image> _images = {};
  static Future<void>? _loading;

  static Map<String, ui.Image> get images => _images;

  /// Decodes the eight pieces (once).
  static Future<void> load() => _loading ??= () async {
        for (final n in names) {
          final data =
              await rootBundle.load('assets/visuals/tower_border/$n.png');
          final codec =
              await ui.instantiateImageCodec(data.buffer.asUint8List());
          _images[n] = (await codec.getNextFrame()).image;
        }
      }();

  /// Tests only: forget what was decoded.
  static void reset() {
    _images.clear();
    _loading = null;
  }
}

class TowerBorder extends StatefulWidget {
  const TowerBorder({super.key});

  @override
  State<TowerBorder> createState() => _TowerBorderState();
}

class _TowerBorderState extends State<TowerBorder> {
  bool _ready =
      TowerBorderImages.images.length == TowerBorderImages.names.length;

  @override
  void initState() {
    super.initState();
    if (!_ready) {
      TowerBorderImages.load().then((_) {
        if (mounted) setState(() => _ready = true);
      }).catchError((_) {});
    }
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: RepaintBoundary(
          child: CustomPaint(
            key: const Key('tower_border'),
            size: Size.infinite,
            painter: _ready ? const TowerBorderPainter() : null,
          ),
        ),
      );
}

class TowerBorderPainter extends CustomPainter {
  const TowerBorderPainter();

  static final Paint _paint = Paint()
    ..filterQuality = FilterQuality.none
    ..isAntiAlias = false;

  @override
  void paint(Canvas canvas, Size size) {
    final im = TowerBorderImages.images;
    if (im.length != TowerBorderImages.names.length) return;
    const k = towerBorderPixel;
    final w = size.width, h = size.height;
    void draw(String name, double x, double y, {double? cropW, double? cropH}) {
      final img = im[name]!;
      final sw = cropW == null ? img.width.toDouble() : cropW / k;
      final sh = cropH == null ? img.height.toDouble() : cropH / k;
      canvas.drawImageRect(img, Rect.fromLTWH(0, 0, sw, sh),
          Rect.fromLTWH(x, y, sw * k, sh * k), _paint);
    }

    final corner = im['corner_tl']!.width * k; // 80
    final edgeW = im['edge_top']!.width * k; // 192: one tile's period
    final thick = im['edge_top']!.height * k; // 40
    // The edges, each tile from [corner] on, the last one cropped.
    for (var x = corner; x < w - corner; x += edgeW) {
      final cw = (w - corner - x).clamp(0.0, edgeW);
      draw('edge_top', x, 0, cropW: cw);
      draw('edge_bottom', x, h - thick, cropW: cw);
    }
    for (var y = corner; y < h - corner; y += edgeW) {
      final ch = (h - corner - y).clamp(0.0, edgeW);
      draw('edge_left', 0, y, cropH: ch);
      draw('edge_right', w - thick, y, cropH: ch);
    }
    draw('corner_tl', 0, 0);
    draw('corner_tr', w - corner, 0);
    draw('corner_bl', 0, h - corner);
    draw('corner_br', w - corner, h - corner);
  }

  @override
  bool shouldRepaint(TowerBorderPainter old) => false;
}
