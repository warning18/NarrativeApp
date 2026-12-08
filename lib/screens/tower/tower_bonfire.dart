// The calm floor (the user's idea, "show the user waiting next to a bonfire in
// place of the fight preview"): on an ordinary floor the foes' plate and the
// hero's plate give way to the hero standing by a bonfire, his health under
// them and the name of the foe he will meet ("Next: Inquisition Warden", or
// "Next: 3 foes: ..." on a pack floor). The ambush chip, the weather tag and
// Fight stay. Elite and boss floors keep the foe preview. The fire is drawn in
// code (a flicker of three flame layers at 150 ms, sparks, a warm glow); Art's
// painted fire and seated heroes replace it later. Reduce Motion: the fire and
// the hero stand still. Looks only.
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_strings.dart';
import '../../widgets/hero_anim.dart';
import 'ink/ink_figure.dart' show InkFigure;
import 'ink/ink_kit.dart' show InkBar;
import 'ink/ink_palette.dart';
import '../../widgets/fight_sprites.dart' show FightSpriteSet;

/// Whether an ordinary floor shows the bonfire. The tests turn it off (the
/// foes' preview, as before); test/ux_tower_bonfire_test.dart plays it.
bool towerBonfireOn = true;

/// What is under the fire: "Next: Name", or "Next: 3 foes: a, b, c".
String towerBonfireNext(WidgetRef ref, List<String> foes) => foes.length <= 1
    ? tr(ref, 'tower_bonfire_next')
        .replaceAll('{name}', foes.isEmpty ? '?' : foes.first)
    : tr(ref, 'tower_bonfire_next_many')
        .replaceAll('{n}', '${foes.length}')
        .replaceAll('{names}', foes.join(', '));

class TowerBonfireScene extends ConsumerWidget {
  const TowerBonfireScene({
    super.key,
    required this.plate,
    required this.sprite,
    required this.raceId,
    required this.professionId,
    required this.health,
    required this.healthText,
    required this.healthKey,
    required this.foes,
  });

  final String plate;
  final FightSpriteSet sprite;
  final String raceId, professionId;
  final double health;
  final String healthText;
  final Key healthKey;
  final List<String> foes;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      key: const Key('tower_bonfire'),
      children: [
        Container(
          height: 176,
          decoration: BoxDecoration(
              color: inkBlack, border: Border.all(color: inkPaper, width: 2)),
          child: ClipRect(
            child: Stack(fit: StackFit.expand, children: [
              Image.asset(plate,
                  fit: BoxFit.cover, filterQuality: FilterQuality.none),
              ColoredBox(color: inkBlack.withValues(alpha: 0.72)),
              const Positioned(right: 36, bottom: 14, child: TowerFire()),
              Positioned(
                left: 28,
                bottom: 10,
                child: raceId.isEmpty
                    ? InkFigure(sprite, size: 96)
                    : HeroAnim(
                        key: const Key('tower_hero_anim'),
                        raceId: raceId,
                        professionId: professionId,
                        size: 96,
                        ink: true,
                        still: InkFigure(sprite, size: 96)),
              ),
            ]),
          ),
        ),
        const SizedBox(height: 8),
        Row(children: [
          Text(tr(ref, 'tower_your_health'),
              style: theme.textTheme.labelSmall
                  ?.copyWith(color: inkGrey, letterSpacing: 1)),
          const SizedBox(width: 8),
          Expanded(child: InkBar(value: health, height: 6)),
          const SizedBox(width: 8),
          Text(healthText,
              key: healthKey,
              style: theme.textTheme.bodySmall?.copyWith(color: inkPaper)),
        ]),
        const SizedBox(height: 6),
        Container(
          key: const Key('tower_bonfire_next'),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
              color: inkBlack, border: Border.all(color: inkGrey, width: 1.5)),
          child: Text(towerBonfireNext(ref, foes),
              style: theme.textTheme.bodyMedium?.copyWith(color: inkPaper)),
        ),
      ],
    );
  }
}

/// The fire: a warm glow, three layers of flame that flicker every 150 ms and a
/// few sparks that rise; still under Reduce Motion.
class TowerFire extends StatefulWidget {
  const TowerFire({super.key});

  @override
  State<TowerFire> createState() => _TowerFireState();
}

class _TowerFireState extends State<TowerFire>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(seconds: 2));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) {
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
  Widget build(BuildContext context) => SizedBox(
        key: const Key('tower_fire'),
        width: 120,
        height: 140,
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) => CustomPaint(
              painter: _FirePainter(MediaQuery.of(context).disableAnimations
                  ? 0
                  : (_c.value * 2000 / 150).floor())),
        ),
      );
}

class _FirePainter extends CustomPainter {
  _FirePainter(this.step);

  /// The flicker step (150 ms each).
  final int step;

  static const _cell = 4.0;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2, base = size.height - 10;
    // The glow on the ground and the walls.
    final glow = Paint()
      ..shader = const RadialGradient(colors: [
        Color(0x66FF9A32),
        Color(0x00FF9A32),
      ]).createShader(
          Rect.fromCircle(center: Offset(cx, base - 30), radius: 90));
    canvas.drawCircle(Offset(cx, base - 30), 90, glow);
    final p = Paint()..isAntiAlias = false;
    void cellAt(int gx, int gy, Color c) {
      canvas.drawRect(
          Rect.fromLTWH(cx + gx * _cell, base - gy * _cell, _cell, _cell),
          p..color = c);
    }

    // Stones and logs.
    for (var gx = -9; gx <= 9; gx++) {
      if (gx.abs() > 6 && gx.abs() <= 9) cellAt(gx, 0, const Color(0xFF3A3F4A));
    }
    for (var gx = -6; gx <= 6; gx++) {
      cellAt(gx, 1, const Color(0xFF5C3A20));
      if (gx.abs() < 5) cellAt(gx, 2, const Color(0xFF7A4C28));
    }
    // The flame: three layers, each swaying a cell and growing a row or two
    // from step to step.
    final sway = [0, 1, 0, -1][step % 4];
    final grow = [0, 2, 1, 3][(step ~/ 2) % 4];
    void layer(Color c, int height, double width) {
      for (var gy = 0; gy < height; gy++) {
        final t = gy / height;
        // A teardrop: wide at the foot, a tongue at the tip.
        final half = (width *
                math.pow(1 - t, 0.85) *
                (0.55 + 0.45 * math.min(1.0, t * 4)))
            .round()
            .clamp(0, 9);
        final shift = (sway * t * 2).round();
        for (var gx = -half; gx <= half; gx++) {
          cellAt(gx + shift, gy + 3, c);
        }
      }
    }

    layer(const Color(0xFFC83C14), 22 + grow, 8);
    layer(const Color(0xFFFA8220), 16 + grow, 5.5);
    layer(const Color(0xFFFFD75A), 9 + (grow ~/ 2), 3);
    // Sparks.
    for (var i = 0; i < 6; i++) {
      final life = (step * 0.35 + i * 1.7) % 6;
      final gx = ((i * 5 + step ~/ 3) % 13) - 6 + (life * 0.6).round();
      final gy = 22 + (life * 4).round();
      cellAt(
          gx, gy, i.isEven ? const Color(0xFFFFC850) : const Color(0xFFFF8C28));
    }
  }

  @override
  bool shouldRepaint(_FirePainter old) => old.step != step;
}
