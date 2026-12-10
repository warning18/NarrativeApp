// The Tower's pixel-art pieces for panels and buttons (v2.10.293, the user's
// pick of the pre-fight screen, 10 December 2026): a plaque, a button, a
// bitmap icon. Each is drawn by code, and drawn from Art's 9-slice file once
// that file is in the bundle (assets/visuals/ui/), so her pieces slot in
// without a change here.
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../theme/palette.dart';

/// Art's 9-slice pieces, by asset (null: not in the bundle, the code draws).
final Map<String, Future<ui.Image?>> _slices = {};

Future<ui.Image?> _slice(String asset) => _slices.putIfAbsent(asset, () async {
      try {
        final data = await rootBundle.load(asset);
        final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
        return (await codec.getNextFrame()).image;
      } catch (_) {
        return null;
      }
    });

/// Where Art's pieces stand.
const String pixelPlaqueAsset = 'assets/visuals/ui/fight_plaque.png';
const String pixelButtonAsset = 'assets/visuals/ui/fight_button.png';
const String pixelButtonPressedAsset =
    'assets/visuals/ui/fight_button_pressed.png';

/// A 9-slice frame: Art's [asset] (corners [slice] px) when it is there, else
/// [fallback]. [tint] recolours a neutral mask.
class PixelNine extends StatelessWidget {
  const PixelNine({
    super.key,
    required this.asset,
    required this.slice,
    required this.fallback,
    required this.child,
    this.tint,
    this.padding = EdgeInsets.zero,
  });

  final String asset;
  final double slice;
  final CustomPainter Function() fallback;
  final Widget child;
  final Color? tint;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => FutureBuilder<ui.Image?>(
        future: _slice(asset),
        builder: (context, snap) {
          final image = snap.data;
          return CustomPaint(
            painter:
                image == null ? fallback() : _NinePainter(image, slice, tint),
            child: Padding(padding: padding, child: child),
          );
        },
      );
}

class _NinePainter extends CustomPainter {
  _NinePainter(this.image, this.slice, this.tint);
  final ui.Image image;
  final double slice;
  final Color? tint;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..filterQuality = FilterQuality.none
      ..isAntiAlias = false;
    if (tint != null) {
      paint.colorFilter = ColorFilter.mode(tint!, BlendMode.srcIn);
    }
    final center =
        Rect.fromLTRB(slice, slice, image.width - slice, image.height - slice);
    canvas.drawImageNine(image, center, Offset.zero & size, paint);
  }

  @override
  bool shouldRepaint(_NinePainter old) =>
      old.image != image || old.slice != slice || old.tint != tint;
}

const Color _plaqueFill = Color(0xFF0C0C10);

/// The plaque drawn by code: a dark slab, a two pixel frame in [color], a stud
/// at each corner.
class _PlaquePainter extends CustomPainter {
  const _PlaquePainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = _plaqueFill);
    canvas.drawRect(
        Offset.zero & size,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..color = color);
    final stud = Paint()..color = color;
    for (final p in [
      Offset.zero,
      Offset(size.width - 4, 0),
      Offset(0, size.height - 4),
      Offset(size.width - 4, size.height - 4),
    ]) {
      canvas.drawRect(Rect.fromLTWH(p.dx, p.dy, 4, 4), stud);
    }
  }

  @override
  bool shouldRepaint(_PlaquePainter old) => old.color != color;
}

/// A pixel plaque: [child] on a dark slab with a frame in [color].
class PixelPlaque extends StatelessWidget {
  const PixelPlaque({
    super.key,
    required this.color,
    required this.child,
    this.onTap,
    this.minHeight = 30,
    this.padding = const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
  });

  final Color color;
  final Widget child;
  final VoidCallback? onTap;
  final double minHeight;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final plaque = ConstrainedBox(
      constraints: BoxConstraints(minHeight: minHeight),
      child: PixelNine(
        asset: pixelPlaqueAsset,
        slice: 8,
        tint: color,
        fallback: () => _PlaquePainter(color),
        padding: padding,
        child: child,
      ),
    );
    return onTap == null
        ? plaque
        : GestureDetector(
            behavior: HitTestBehavior.opaque, onTap: onTap, child: plaque);
  }
}

/// A pixel bitmap icon: rows of '#' and '.', drawn as blocks of [scale] px.
class PixelBitmap extends StatelessWidget {
  const PixelBitmap(this.rows,
      {super.key, required this.color, this.scale = 2});

  final List<String> rows;
  final Color color;
  final double scale;

  @override
  Widget build(BuildContext context) => CustomPaint(
      size: Size(rows.first.length * scale, rows.length * scale),
      painter: _BitmapPainter(rows, color, scale));
}

class _BitmapPainter extends CustomPainter {
  const _BitmapPainter(this.rows, this.color, this.scale);
  final List<String> rows;
  final Color color;
  final double scale;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = color;
    for (var y = 0; y < rows.length; y++) {
      for (var x = 0; x < rows[y].length; x++) {
        if (rows[y][x] == '#') {
          canvas.drawRect(Rect.fromLTWH(x * scale, y * scale, scale, scale), p);
        }
      }
    }
  }

  @override
  bool shouldRepaint(_BitmapPainter old) =>
      old.rows != rows || old.color != color || old.scale != scale;
}

/// The icons (the effect sheet of Art's replaces them when it lands).
const List<String> pixelSwords = [
  '#......#.',
  '##....##.',
  '.##..##..',
  '..####...',
  '...##....',
  '..####...',
  '.##..##..',
  '##....##.',
  '#......#.',
];
const List<String> pixelSkull = [
  '.#####.',
  '#######',
  '##.#.##',
  '#######',
  '.#####.',
  '.#.#.#.',
];
const List<String> pixelDrop = [
  '..#..',
  '.###.',
  '#####',
  '#####',
  '.###.',
];
const List<String> pixelHeart = [
  '.##.##.',
  '#######',
  '#######',
  '.#####.',
  '..###..',
  '...#...',
];
const List<String> pixelBlade = [
  '......#',
  '....##.',
  '...##..',
  '#.##...',
  '.###...',
  '..#.#..',
  '#....#.',
];
const List<String> pixelHill = [
  '...#...',
  '..###..',
  '.#####.',
  '#######',
];

const Color _btnRed = Color(0xFFC41E24);
const Color _btnDeep = Color(0xFF3C0A0C);
const Color _btnLight = Color(0xFFEB5A50);
const Color _btnShade = Color(0xFF78121A);
const Color _btnLine = Color(0xFF180406);

class _ButtonPainter extends CustomPainter {
  const _ButtonPainter(this.pressed, this.enabled);
  final bool pressed, enabled;

  @override
  void paint(Canvas canvas, Size size) {
    final o = pressed ? 2.0 : 0.0;
    final w = size.width, h = size.height - 4;
    Paint f(Color c) => Paint()..color = enabled ? c : c.withValues(alpha: 0.4);
    // The slab's depth under it, then the face, the outline and the bevel.
    canvas.drawRect(Rect.fromLTWH(0, 4, w, h), f(_btnDeep));
    final face = Rect.fromLTWH(0, o, w, h);
    canvas.drawRect(face, f(_btnRed));
    canvas.drawRect(
        face,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..color = _btnLine);
    canvas.drawRect(Rect.fromLTWH(3, 3 + o, w - 6, 3), f(_btnLight));
    canvas.drawRect(Rect.fromLTWH(3, h - 6 + o, w - 6, 3), f(_btnShade));
  }

  @override
  bool shouldRepaint(_ButtonPainter old) =>
      old.pressed != pressed || old.enabled != enabled;
}

/// A pixel button: the red slab with its label (and crossed swords), a pressed
/// state 2 px lower. Art's 48 x 48 plate (10 px corners) replaces the slab.
class PixelButton extends StatefulWidget {
  const PixelButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon = pixelSwords,
  });

  final String label;
  final VoidCallback? onPressed;
  final List<String> icon;

  @override
  State<PixelButton> createState() => _PixelButtonState();
}

class _PixelButtonState extends State<PixelButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: enabled ? (_) => setState(() => _down = true) : null,
      onTapCancel: () => setState(() => _down = false),
      onTapUp: (_) => setState(() => _down = false),
      onTap: widget.onPressed,
      child: SizedBox(
        height: 52,
        width: double.infinity,
        child: PixelNine(
          asset: _down ? pixelButtonPressedAsset : pixelButtonAsset,
          slice: 10,
          fallback: () => _ButtonPainter(_down, enabled),
          child: Padding(
            padding: EdgeInsets.only(top: _down ? 2 : 0, bottom: 4),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              PixelBitmap(widget.icon,
                  color:
                      Palette.pixelCream.withValues(alpha: enabled ? 1 : 0.5)),
              const SizedBox(width: 12),
              Text(widget.label,
                  style: TextStyle(
                      fontFamily: 'PixelifySans',
                      fontWeight: FontWeight.w600,
                      fontSize: 18,
                      color: Palette.pixelCream
                          .withValues(alpha: enabled ? 1 : 0.5))),
            ]),
          ),
        ),
      ),
    );
  }
}
