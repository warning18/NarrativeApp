// The dice board of a fight (combat redesign A''): a felt-like surface whose
// look follows the place of the fight (the sand of the dunes, the flagstones
// of a hall...), and the line a selected die draws to its target. Everything
// is drawn in code (patterns and strokes); there is no image to ship.
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart' show Ticker;

import '../screens/tower/ink/ink_palette.dart' show inkBlack, inkDeep, inkPaper;
import '../screens/tower/tower_backdrop.dart' show towerFightDicePlate;
import 'fight_plates.dart' show FightPlateOverride;
import '../screens/tower/tower_look.dart' show TowerPanelStyle;
import '../combat/field_anomaly.dart' show FightStage;
import '../theme/palette.dart';
import 'fight_plates.dart' show FightPlateImages;

/// The board's base colour for [stage] (also the colour of its edge glow).
Color _fightBoardBase(FightStage stage) => switch (stage) {
      FightStage.fields => const Color(0xFF3D5233),
      FightStage.dunes => const Color(0xFFC9A96A),
      FightStage.saltFlats => const Color(0xFFD8D9D2),
      FightStage.waves => const Color(0xFF2D5F78),
      FightStage.ash => const Color(0xFF26242A),
      FightStage.terraces => const Color(0xFF6C6A5E),
      FightStage.cliffs => const Color(0xFF58565C),
      FightStage.reeds => const Color(0xFF3F4A36),
      FightStage.snow => const Color(0xFFDFE8EF),
      FightStage.glass => const Color(0xFF1C2B3A),
      FightStage.hall => const Color(0xFF4A4036),
      FightStage.cityRoad => const Color(0xFF2F2E33),
      FightStage.shipDeck => const Color(0xFF7A5836),
      FightStage.ruins => const Color(0xFF5A5854),
      FightStage.woods => const Color(0xFF2E3B28),
      FightStage.ford => const Color(0xFF3A6A7C),
      FightStage.burntFields => Palette.night15,
      FightStage.oasis => const Color(0xFFD2B676),
      FightStage.caravanRoad => const Color(0xFF9A7C52),
      FightStage.quay => const Color(0xFF55606A),
      FightStage.pass => const Color(0xFF6E6A70),
    };

/// Paints the board's surface for [stage]: the same picture every time (a
/// fixed seed), never animated.
class _FightBoardPainter extends CustomPainter {
  const _FightBoardPainter(this.stage, [this.tint, this.lean = 0.38]);

  final FightStage stage;

  /// The ground colour of the picture behind the board: the surface leans
  /// towards it, so the board and the picture are one place.
  final Color? tint;

  /// How far the surface leans to [tint].
  final double lean;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final r = math.Random(stage.index * 97 + 13);
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()..color = _fightBoardBase(stage),
    );
    Paint stroke(Color c, double width, [double alpha = 1]) => Paint()
      ..color = c.withValues(alpha: alpha)
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;
    Paint fill(Color c, [double alpha = 1]) =>
        Paint()..color = c.withValues(alpha: alpha);
    double rx(double a, double b) => a + r.nextDouble() * (b - a);

    switch (stage) {
      case FightStage.fields:
        for (var i = 0; i < 8; i++) {
          canvas.drawOval(
            Rect.fromCenter(
              center: Offset(rx(0, w), rx(0, h)),
              width: rx(28, 72),
              height: rx(10, 20),
            ),
            fill(const Color(0xFF4A3D2A), 0.35),
          );
        }
        for (var i = 0; i < 150; i++) {
          final x = rx(5, w - 5);
          final y = rx(10, h);
          final p = Path()
            ..moveTo(x, y)
            ..relativeLineTo(-2, -7)
            ..moveTo(x, y)
            ..relativeLineTo(1, -8)
            ..moveTo(x, y)
            ..relativeLineTo(4, -6);
          canvas.drawPath(p, stroke(const Color(0xFF5C7A45), 1.4));
        }
      case FightStage.dunes:
        for (var y = 30.0; y < h; y += 34) {
          final a = Path()
            ..moveTo(0, y)
            ..quadraticBezierTo(w * 0.25, y - 14, w * 0.5, y)
            ..quadraticBezierTo(w * 0.75, y + 14, w, y);
          canvas.drawPath(a, stroke(const Color(0xFFA98A4E), 2, 0.55));
          final b = Path()
            ..moveTo(0, y + 9)
            ..quadraticBezierTo(w * 0.25, y - 4, w * 0.5, y + 9)
            ..quadraticBezierTo(w * 0.75, y + 22, w, y + 9);
          canvas.drawPath(b, stroke(const Color(0xFFE6CF94), 2, 0.5));
        }
      case FightStage.saltFlats:
        for (var i = 0; i < 60; i++) {
          final p = Path()..moveTo(rx(0, w), rx(0, h));
          p.relativeLineTo(rx(-30, 30), rx(-30, 30));
          p.relativeLineTo(rx(-30, 30), rx(-20, 30));
          canvas.drawPath(p, stroke(const Color(0xFF9FA39A), 1.6));
        }
      case FightStage.waves:
        for (var y = 18.0; y < h; y += 26) {
          final p = Path()..moveTo(0, y);
          for (var k = 0; k < 4; k++) {
            p.relativeQuadraticBezierTo(w / 8, -10, w / 4, 0);
          }
          canvas.drawPath(p, stroke(const Color(0xFF8CC4D8), 2, 0.55));
        }
      case FightStage.ash:
        for (var i = 0; i < 14; i++) {
          final p = Path()
            ..moveTo(rx(0, w), rx(0, h))
            ..relativeLineTo(rx(-40, 40), rx(-10, 10));
          canvas.drawPath(p, stroke(const Color(0xFF12100F), 3));
        }
        for (var i = 0; i < 160; i++) {
          final c = [
            Palette.orange52,
            const Color(0xFFF2A24A),
            const Color(0xFF5B5860),
          ][r.nextInt(3)];
          canvas.drawCircle(Offset(rx(0, w), rx(0, h)), rx(1, 2), fill(c, 0.7));
        }
      case FightStage.terraces:
        for (var i = 0; i < 5; i++) {
          final rect = Rect.fromLTWH(0, i * h / 5, w, h / 5);
          canvas.drawRect(
            rect,
            fill(
              [
                const Color(0xFF7A776A),
                const Color(0xFF6C6A5E),
                const Color(0xFF827F70),
              ][i % 3],
            ),
          );
          canvas.drawRect(rect, stroke(const Color(0xFF3C3B34), 2));
        }
      case FightStage.cliffs:
        for (var i = 0; i < 24; i++) {
          final p = Path()
            ..moveTo(rx(0, w), rx(0, h))
            ..relativeLineTo(rx(-60, 60), rx(10, 60))
            ..relativeLineTo(rx(-40, 40), rx(10, 40));
          canvas.drawPath(p, stroke(const Color(0xFF2C2B30), 2.2));
          final q = Path()
            ..moveTo(rx(0, w), rx(0, h))
            ..relativeLineTo(rx(-50, 50), rx(10, 40));
          canvas.drawPath(q, stroke(const Color(0xFF7B7980), 1.5));
        }
      case FightStage.reeds:
        for (var i = 0; i < 7; i++) {
          canvas.drawOval(
            Rect.fromCenter(
              center: Offset(rx(0, w), rx(0, h)),
              width: rx(40, 100),
              height: rx(16, 36),
            ),
            fill(const Color(0xFF2C4A52), 0.7),
          );
        }
        for (var i = 0; i < 60; i++) {
          final x = rx(5, w - 5);
          final y = rx(30, h);
          final p = Path()
            ..moveTo(x, y)
            ..relativeLineTo(-3, -22)
            ..moveTo(x, y)
            ..relativeLineTo(2, -26)
            ..moveTo(x, y)
            ..relativeLineTo(6, -18);
          canvas.drawPath(p, stroke(const Color(0xFF8A9A52), 1.6));
        }
      case FightStage.snow:
        for (var i = 0; i < 14; i++) {
          final c = Offset(rx(0, w), rx(0, h));
          canvas.drawOval(
            Rect.fromCenter(center: c, width: rx(60, 140), height: rx(12, 28)),
            fill(Colors.white, 0.7),
          );
          final p = Path()
            ..moveTo(c.dx, c.dy)
            ..relativeLineTo(rx(20, 50), 6);
          canvas.drawPath(p, stroke(const Color(0xFFB5C6D6), 2));
        }
      case FightStage.glass:
        for (var i = 0; i < 16; i++) {
          final p = Path()
            ..moveTo(rx(0, w), rx(0, h))
            ..lineTo(rx(0, w), rx(0, h))
            ..lineTo(rx(0, w), rx(0, h))
            ..close();
          canvas.drawPath(
            p,
            fill(
              [
                const Color(0xFF2B5A6A),
                const Color(0xFF3A2F5E),
                const Color(0xFF1F7A78),
              ][r.nextInt(3)],
              0.35,
            ),
          );
          canvas.drawPath(p, stroke(const Color(0xFF9FE0E8), 1));
        }
      case FightStage.hall:
        final cell = Size(w / 6, h / 5);
        for (var row = 0; row < 5; row++) {
          for (var col = -1; col < 7; col++) {
            final x = col * cell.width + (row.isOdd ? cell.width / 2 : 0);
            final rect = Rect.fromLTWH(
              x,
              row * cell.height,
              cell.width,
              cell.height,
            );
            canvas.drawRect(
              rect,
              fill(
                [
                  const Color(0xFF5A4F42),
                  const Color(0xFF4F453A),
                  const Color(0xFF625648),
                ][r.nextInt(3)],
              ),
            );
            canvas.drawRect(rect, stroke(Palette.night14, 2));
          }
        }
      case FightStage.cityRoad:
        // Cobblestones in offset rows, a wet gleam across them.
        for (var row = 0; row * 24.0 < h; row++) {
          for (var x = row.isOdd ? -20.0 : 0.0; x < w; x += 40) {
            final stone = RRect.fromRectAndRadius(
              Rect.fromLTWH(x + 1, row * 24.0 + 1, 38, 22),
              const Radius.circular(7),
            );
            canvas.drawRRect(
              stone,
              fill(
                [
                  const Color(0xFF6D6B70),
                  const Color(0xFF5F5D63),
                  const Color(0xFF77747A),
                ][r.nextInt(3)],
              ),
            );
            canvas.drawRRect(stone, stroke(const Color(0xFF2F2E33), 2));
          }
        }
        final wet = Path()
          ..moveTo(0, h * 0.43)
          ..quadraticBezierTo(w * 0.25, h * 0.4, w * 0.5, h * 0.45)
          ..quadraticBezierTo(w * 0.75, h * 0.5, w, h * 0.43)
          ..lineTo(w, h * 0.55)
          ..quadraticBezierTo(w * 0.75, h * 0.57, w * 0.5, h * 0.54)
          ..quadraticBezierTo(w * 0.25, h * 0.58, 0, h * 0.56)
          ..close();
        canvas.drawPath(wet, fill(const Color(0xFF1D3A4A), 0.45));
      case FightStage.shipDeck:
        // Planks with their nails and a joint here and there.
        final plank = h / 9;
        for (var i = 0; i < 9; i++) {
          final rect = Rect.fromLTWH(0, i * plank, w, plank);
          canvas.drawRect(
            rect,
            fill(
              [
                const Color(0xFF86623C),
                const Color(0xFF795733),
                const Color(0xFF8D6A42),
              ][i % 3],
            ),
          );
          canvas.drawRect(rect, stroke(const Color(0xFF3A2814), 2));
          for (final x in [14.0, w - 14]) {
            canvas.drawCircle(
              Offset(x, i * plank + plank / 2),
              2.2,
              fill(const Color(0xFF2A1D0E)),
            );
          }
          final joint = rx(60, w - 60);
          canvas.drawLine(
            Offset(joint, i * plank),
            Offset(joint, (i + 1) * plank),
            stroke(const Color(0xFF3A2814), 2),
          );
        }
      case FightStage.ruins:
        // Broken flagstones, cracks between them, moss in the joints.
        for (var row = 0; row < 5; row++) {
          for (var col = -1; col < 6; col++) {
            final x = col * w / 5 + (row.isOdd ? w / 10 : 0);
            final rect = Rect.fromLTWH(
              x + rx(-2, 2),
              row * h / 5,
              w / 5,
              h / 5 + rx(-3, 3),
            );
            canvas.drawRect(
              rect,
              fill(
                [
                  const Color(0xFF65635E),
                  const Color(0xFF55534F),
                  const Color(0xFF6E6C66),
                ][r.nextInt(3)],
              ),
            );
            canvas.drawRect(rect, stroke(Palette.night16, 2));
          }
        }
        for (var i = 0; i < 18; i++) {
          canvas.drawOval(
            Rect.fromCenter(
              center: Offset(rx(0, w), rx(0, h)),
              width: rx(16, 40),
              height: rx(6, 12),
            ),
            fill(const Color(0xFF4A6B3A), 0.55),
          );
        }
      case FightStage.woods:
        // A floor of leaves and roots under the trees.
        for (var i = 0; i < 120; i++) {
          canvas.drawOval(
            Rect.fromCenter(
              center: Offset(rx(0, w), rx(0, h)),
              width: rx(6, 14),
              height: 4,
            ),
            fill(
              [
                const Color(0xFF6B4A22),
                const Color(0xFF8A5B24),
                const Color(0xFF4A5C2A),
              ][r.nextInt(3)],
              0.7,
            ),
          );
        }
        for (var i = 0; i < 9; i++) {
          final p = Path()
            ..moveTo(rx(0, w), rx(0, h))
            ..relativeQuadraticBezierTo(
              rx(-30, 30),
              rx(10, 40),
              rx(-50, 50),
              rx(20, 60),
            );
          canvas.drawPath(p, stroke(Palette.night8b, 4));
        }
      case FightStage.ford:
        // Shallow water over a stony bed, stepping stones across.
        for (var y = 14.0; y < h; y += 22) {
          final p = Path()..moveTo(0, y);
          for (var k = 0; k < 4; k++) {
            p.relativeQuadraticBezierTo(w / 8, -7, w / 4, 0);
          }
          canvas.drawPath(p, stroke(const Color(0xFFA6D2E0), 1.8, 0.5));
        }
        for (var i = 0; i < 26; i++) {
          canvas.drawOval(
            Rect.fromCenter(
              center: Offset(rx(0, w), rx(0, h)),
              width: rx(18, 40),
              height: rx(10, 20),
            ),
            fill(const Color(0xFF6E7A78), 0.8),
          );
        }
      case FightStage.burntFields:
        // Charred earth, burnt stubble, a few embers still red.
        for (var i = 0; i < 9; i++) {
          canvas.drawOval(
            Rect.fromCenter(
              center: Offset(rx(0, w), rx(0, h)),
              width: rx(40, 100),
              height: rx(10, 26),
            ),
            fill(const Color(0xFF14100E), 0.6),
          );
        }
        for (var i = 0; i < 130; i++) {
          final x = rx(5, w - 5);
          final y = rx(10, h);
          canvas.drawLine(
            Offset(x, y),
            Offset(x + rx(-3, 3), y - rx(5, 11)),
            stroke(const Color(0xFF0E0B0A), 1.6),
          );
        }
        for (var i = 0; i < 40; i++) {
          canvas.drawCircle(
            Offset(rx(0, w), rx(0, h)),
            rx(1, 2),
            fill(Palette.orange52, 0.8),
          );
        }
      case FightStage.oasis:
        // Sand ripples around a pool, a few palms' shade.
        for (var y = 26.0; y < h; y += 30) {
          final p = Path()
            ..moveTo(0, y)
            ..quadraticBezierTo(w * 0.3, y - 10, w * 0.6, y)
            ..quadraticBezierTo(w * 0.8, y + 8, w, y);
          canvas.drawPath(p, stroke(const Color(0xFFB09858), 2, 0.5));
        }
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(w * 0.5, h * 0.52),
            width: w * 0.55,
            height: h * 0.3,
          ),
          fill(const Color(0xFF3F8FA0), 0.85),
        );
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(w * 0.5, h * 0.52),
            width: w * 0.55,
            height: h * 0.3,
          ),
          stroke(const Color(0xFF4F7A3A), 5),
        );
        for (var i = 0; i < 6; i++) {
          canvas.drawCircle(
            Offset(rx(0, w), rx(0, h)),
            rx(8, 18),
            fill(const Color(0xFF4F7A3A), 0.5),
          );
        }
      case FightStage.caravanRoad:
        // A packed dirt road with two wheel ruts and stones at its edge.
        for (var side = 0; side < 2; side++) {
          final y = h * (side == 0 ? 0.36 : 0.64);
          final p = Path()
            ..moveTo(0, y)
            ..quadraticBezierTo(w * 0.5, y + (side == 0 ? 10 : -10), w, y);
          canvas.drawPath(p, stroke(Palette.orange28, 9, 0.6));
          canvas.drawPath(p, stroke(const Color(0xFFB59A70), 2, 0.7));
        }
        for (var i = 0; i < 50; i++) {
          canvas.drawCircle(
            Offset(rx(0, w), rx(0, h)),
            rx(1.5, 4),
            fill(const Color(0xFF6E5A40), 0.8),
          );
        }
      case FightStage.quay:
        // Dressed stone blocks of a harbour, an iron ring, a wet edge.
        for (var row = 0; row < 6; row++) {
          for (var col = -1; col < 5; col++) {
            final x = col * w / 4 + (row.isOdd ? w / 8 : 0);
            final rect = Rect.fromLTWH(x, row * h / 6, w / 4, h / 6);
            canvas.drawRect(
              rect,
              fill(
                [
                  const Color(0xFF5C6770),
                  const Color(0xFF4F5A63),
                  const Color(0xFF66727B),
                ][r.nextInt(3)],
              ),
            );
            canvas.drawRect(rect, stroke(const Color(0xFF2A3036), 2));
          }
        }
        canvas.drawCircle(
          Offset(w * 0.12, h * 0.2),
          9,
          stroke(const Color(0xFF1B1F23), 4),
        );
        canvas.drawRect(
          Rect.fromLTWH(0, h * 0.86, w, h * 0.14),
          fill(const Color(0xFF2D5F78), 0.7),
        );
      case FightStage.pass:
        // Bare rock of a mountain pass, snow in its hollows.
        for (var i = 0; i < 20; i++) {
          final p = Path()
            ..moveTo(rx(0, w), rx(0, h))
            ..relativeLineTo(rx(-50, 50), rx(10, 50));
          canvas.drawPath(p, stroke(const Color(0xFF2E2C32), 2));
        }
        for (var i = 0; i < 9; i++) {
          canvas.drawOval(
            Rect.fromCenter(
              center: Offset(rx(0, w), rx(0, h)),
              width: rx(30, 80),
              height: rx(10, 20),
            ),
            fill(Colors.white, 0.75),
          );
        }
    }
    final toward = tint;
    if (toward != null) {
      canvas.drawRect(
        Rect.fromLTWH(0, 0, w, h),
        Paint()..color = toward.withValues(alpha: lean),
      );
    }
    // The edge falls into shadow, so the dice stand out in the middle.
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(0, -0.1),
          radius: 0.95,
          colors: [Palette.clear, Color(0xAA000000)],
          stops: [0.45, 1],
        ).createShader(Rect.fromLTWH(0, 0, w, h)),
    );
  }

  @override
  bool shouldRepaint(_FightBoardPainter old) =>
      old.stage != stage || old.tint != tint || old.lean != lean;
}

/// The board surface for [stage], with [child] (the dice) on it. Rounded and
/// clipped, so what plays on the board (a later event layer) never draws
/// outside it.
class FightBoardSurface extends StatelessWidget {
  const FightBoardSurface({
    super.key,
    required this.stage,
    required this.child,
    this.event,
    this.plate,
  });

  final FightStage stage;

  /// The picture behind the fight (fight_plates.dart): the surface leans
  /// towards its ground colour.
  final String? plate;
  final Widget child;

  /// What breaks over the board (an anomaly), drawn on the skin and under
  /// the dice; clipped to the board.
  final Widget? event;

  @override
  Widget build(BuildContext context) {
    // The Tower's ink (v1.1006): a square frame, the floor in dark greys.
    final inked = TowerPanelStyle.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(inked ? 0 : 18),
        border: Border.all(
          color: inked ? inkPaper : const Color(0xFF4D5B4A),
          width: 2,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(inked ? 0 : 16),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (inked)
              // Art's dice plate of the band (the ground from above), under a
              // veil that keeps the dice and the hint readable (v1.1008).
              Positioned.fill(
                child: RepaintBoundary(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      // The plate's top is a dark archway between two pillars:
                      // behind a die it read as a black ball. The picture is
                      // drawn a third larger from its foot, so the archway is cut
                      // off and only the stone floor is left.
                      Transform.scale(
                        scale: 1.4,
                        alignment: Alignment.bottomCenter,
                        child: Image.asset(
                          key: const Key('fight_board_skin'),
                          towerFightDicePlate(
                            FightPlateOverride.maybeOf(context)?.floor ?? 1,
                          ),
                          fit: BoxFit.cover,
                          alignment: Alignment.bottomCenter,
                          filterQuality: FilterQuality.none,
                          errorBuilder: (c, e, s) =>
                              const ColoredBox(color: inkDeep),
                        ),
                      ),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              inkBlack.withValues(alpha: 0.1),
                              inkBlack.withValues(alpha: 0.55),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              RepaintBoundary(
                child: ValueListenableBuilder<int>(
                  valueListenable: FightPlateImages.loaded,
                  builder: (context, _, __) => CustomPaint(
                    key: const Key('fight_board_skin'),
                    painter: _FightBoardPainter(
                      stage,
                      plate == null ? null : FightPlateImages.tintOf(plate!),
                      plate == null ? 0.38 : FightPlateImages.leanOf(plate!),
                    ),
                  ),
                ),
              ),
            if (event != null) Positioned.fill(child: event!),
            child,
          ],
        ),
      ),
    );
  }
}

/// A curved line from the widget under [from] to the one under [to] (both
/// found by their keys, measured against [space], the Stack it is drawn in),
/// with [label] on it: the target of the selected die.
class FightAimLine extends StatefulWidget {
  const FightAimLine({
    super.key,
    required this.from,
    required this.to,
    required this.space,
    required this.color,
    this.label = '',
    this.threat = false,
    this.dashed = false,
  });

  /// A blow on its way (a foe's intent, the Tower's ink): an arrow head at the
  /// target, [dashed] when only who it falls on is read.
  final bool threat;
  final bool dashed;

  final GlobalKey from;
  final GlobalKey to;
  final GlobalKey space;
  final Color color;
  final String label;

  @override
  State<FightAimLine> createState() => _FightAimLineState();
}

class _FightAimLineState extends State<FightAimLine>
    with SingleTickerProviderStateMixin {
  Offset? _a;
  Offset? _b;

  // The ends are measured every frame: the cards and figures it joins move
  // (a sprite loads, the hint under the dice changes its height) after the
  // line is first drawn.
  late final Ticker _ticker = createTicker((_) => _measure())..start();

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  void _measure() {
    // The box of [key] in the space's own coordinates.
    Rect? local(GlobalKey key, GlobalKey space) {
      final box = key.currentContext?.findRenderObject();
      final root = space.currentContext?.findRenderObject();
      if (box is! RenderBox ||
          root is! RenderBox ||
          !box.hasSize ||
          !root.hasSize) {
        return null;
      }
      // Through the whole transform, so a box drawn scaled down (a figure in
      // a FittedBox) gives the rectangle it covers on screen.
      final onScreen = MatrixUtils.transformRect(
        box.getTransformTo(null),
        Offset.zero & box.size,
      );
      return Rect.fromPoints(
        root.globalToLocal(onScreen.topLeft),
        root.globalToLocal(onScreen.bottomRight),
      );
    }

    final from = local(widget.from, widget.space);
    final to = local(widget.to, widget.space);
    final a = from?.center;
    // The line ends on the edge of the target card that faces the die, not
    // on its middle, which would hide the card's health and name.
    final b = to == null || a == null
        ? null
        : Offset(to.center.dx, a.dy > to.center.dy ? to.bottom : to.top);
    if (a != _a || b != _b) {
      if (!mounted) return;
      setState(() {
        _a = a;
        _b = b;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
    final a = _a;
    final b = _b;
    if (a == null || b == null) return const SizedBox.shrink();
    final mid = Offset.lerp(a, b, 0.5)!;
    return IgnorePointer(
      child: Stack(
        key: const Key('fight_aim_line'),
        // The line runs up over the cards to its target, outside the board's
        // own box: a Stack clips to its bounds unless told not to.
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _AimPainter(
                a,
                b,
                widget.color,
                threat: widget.threat,
                dashed: widget.dashed,
              ),
            ),
          ),
          if (widget.label.isNotEmpty)
            Positioned(
              left: mid.dx - 50,
              top: mid.dy - 11,
              width: 100,
              child: Center(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: const Color(0xF015131A),
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(color: widget.color),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2,
                    ),
                    child: _label(widget.label),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// The text of the aim bubble. A block reads as a shield drawn as an icon
/// ("⛨3" in the label): the glyph is not in every font and showed as an empty
/// box.
Widget _label(String label) {
  const style = TextStyle(
    fontSize: 11,
    color: Colors.white,
    fontWeight: FontWeight.w600,
  );
  if (label.startsWith('⛨')) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.shield, size: 12, color: Colors.white),
        const SizedBox(width: 3),
        Text(
          label.substring(1),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: style,
        ),
      ],
    );
  }
  return Text(
    label,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: style,
  );
}

class _AimPainter extends CustomPainter {
  const _AimPainter(
    this.a,
    this.b,
    this.color, {
    this.threat = false,
    this.dashed = false,
  });

  final Offset a;
  final Offset b;
  final Color color;
  final bool threat;
  final bool dashed;

  @override
  void paint(Canvas canvas, Size size) {
    final mid = Offset.lerp(a, b, 0.5)!;
    final bend = Offset((b.dy - a.dy).sign * 24, 0);
    final path = Path()
      ..moveTo(a.dx, a.dy)
      ..quadraticBezierTo(mid.dx + bend.dx, mid.dy, b.dx, b.dy);
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = threat ? 3 : 3.5
      ..strokeCap = StrokeCap.round;
    if (dashed) {
      // Only who the blow falls on is read: a broken line.
      for (final m in path.computeMetrics()) {
        for (var d = 0.0; d < m.length; d += 14) {
          canvas.drawPath(m.extractPath(d, math.min(d + 8, m.length)), stroke);
        }
      }
    } else {
      canvas.drawPath(path, stroke);
    }
    if (threat) {
      // An arrow head at the target, along the line's last stretch.
      final m = path.computeMetrics().first;
      final end = m.getTangentForOffset(m.length)!;
      final back = m.getTangentForOffset(math.max(0, m.length - 10))!;
      final dir = end.position - back.position;
      final n = dir / dir.distance;
      final side = Offset(-n.dy, n.dx);
      canvas.drawPath(
        Path()
          ..moveTo(end.position.dx, end.position.dy)
          ..lineTo(
            (end.position - n * 12 + side * 7).dx,
            (end.position - n * 12 + side * 7).dy,
          )
          ..lineTo(
            (end.position - n * 12 - side * 7).dx,
            (end.position - n * 12 - side * 7).dy,
          )
          ..close(),
        Paint()..color = color,
      );
      return;
    }
    canvas.drawCircle(a, 4, Paint()..color = color);
    canvas.drawCircle(b, 6, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_AimPainter old) =>
      old.a != a ||
      old.b != b ||
      old.color != color ||
      old.threat != threat ||
      old.dashed != dashed;
}
