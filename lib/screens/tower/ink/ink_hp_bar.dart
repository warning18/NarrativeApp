// The Tower fight's health bar, the main readout of a fight (v2.10.222, the
// user: "the current state and the future are mainly shown on the health
// bar"): the health now; poison turns the fill green and its next tick is the
// hatched green end, a stun turns it ice blue, a weakening lays grey stripes
// on it (a stun also rails it in ice, so it shows on a green bar); the blow to
// come is the pale end ("34 » 29 / 34" inside), what a
// guard soaks is the light striped part beside it; low health (a quarter or
// less) has a white frame. No arrows anywhere: this is where it shows.
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../theme/stitched_ink.dart' show InkFonts;
import '../../../theme/motion.dart';
import 'ink_fight_marks.dart' show inkBarText;
import 'ink_palette.dart';

/// A health bar of the Tower's ink.
class InkHpBar extends StatelessWidget {
  const InkHpBar({
    super.key,
    required this.current,
    required this.max,
    this.pending = 0,
    this.absorbed = 0,
    this.poisonTick = 0,
    this.poisoned = false,
    this.stunned = false,
    this.weakened = false,
    this.height = 15,
    this.executeShare,
  });

  final int current, max;

  /// What the blow to come takes off (after armour and block).
  final int pending;

  /// What a guard soaks of that blow.
  final int absorbed;

  /// What poison takes at the start of the next round.
  final int poisonTick;
  final bool poisoned, stunned, weakened;
  final double height;

  /// Where a struck foe falls (a share of its health), or null.
  final double? executeShare;

  @override
  Widget build(BuildContext context) {
    final ratio = max <= 0 ? 0.0 : (current / max).clamp(0.0, 1.0);
    final after = math.max(0, current - pending);
    final afterRatio = max <= 0 ? 0.0 : (after / max).clamp(0.0, 1.0);
    final tick = poisoned ? poisonTick : 0;
    final low = current > 0 && ratio <= 0.25;
    final fill = poisoned
        ? inkPoison
        : stunned
            ? inkIce
            : inkRed;
    final ghost = pending > 0 || tick > 0;
    return ClipRect(
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: fill.withValues(alpha: 0.18),
          border: low
              ? Border.all(color: Colors.white, width: 2)
              : Border.all(color: fill.withValues(alpha: 0.5)),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            LayoutBuilder(
              builder: (context, box) {
                final w = box.maxWidth;
                double at(num v) => w * (v / math.max(1, max)).clamp(0.0, 1.0);
                return Stack(
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: AnimatedContainer(
                        duration: Motion.base,
                        curve: Curves.easeOut,
                        width: w * ratio,
                        height: height,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [fill.withValues(alpha: 0.75), fill],
                          ),
                        ),
                      ),
                    ),
                    // A stun: ice-blue rails along the whole bar, so it shows on a
                    // poisoned (green) bar too.
                    if (stunned)
                      const Positioned.fill(
                        key: Key('hp_stun'),
                        child: IgnorePointer(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              border: Border.symmetric(
                                horizontal: BorderSide(
                                  color: inkIce,
                                  width: 2.5,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    if (weakened && ratio > 0)
                      Positioned(
                        left: 0,
                        width: w * ratio,
                        top: 0,
                        bottom: 0,
                        child: const CustomPaint(
                          key: Key('hp_weaken'),
                          painter: _Hatch(inkWeak, 0.7, 6),
                        ),
                      ),
                    if (pending > 0 && ratio > afterRatio)
                      Positioned(
                        left: w * afterRatio,
                        width: w * (ratio - afterRatio),
                        top: 0,
                        bottom: 0,
                        child: Container(
                          key: const Key('hp_pending'),
                          decoration: BoxDecoration(
                            color: inkGrey.withValues(alpha: 0.9),
                            border: Border(
                              left: BorderSide(
                                color: Colors.white.withValues(alpha: 0.9),
                              ),
                            ),
                          ),
                        ),
                      ),
                    if (tick > 0 && after > 0)
                      Positioned(
                        left: at(math.max(0, after - tick)),
                        width: at(after - math.max(0, after - tick)),
                        top: 0,
                        bottom: 0,
                        child: const CustomPaint(
                          key: Key('hp_poison_tick'),
                          painter: _Hatch(
                            inkPoison,
                            1,
                            4,
                            ground: inkPoisonDeep,
                          ),
                        ),
                      ),
                    if (absorbed > 0 && ratio > 0)
                      Positioned(
                        left: at(math.max(0, after - tick - absorbed)),
                        width: at(
                          math.min(absorbed, math.max(0, after - tick)),
                        ),
                        top: 0,
                        bottom: 0,
                        child: const CustomPaint(
                          key: Key('hp_absorbed'),
                          painter: _Hatch(
                            inkSlate,
                            1,
                            4,
                            ground: inkGuardLight,
                          ),
                        ),
                      ),
                    if (executeShare != null)
                      Positioned(
                        key: const Key('execute_tick'),
                        left: w * executeShare! - 0.75,
                        width: 1.5,
                        top: 0,
                        bottom: 0,
                        child: ColoredBox(
                          color: Colors.white.withValues(alpha: 0.85),
                        ),
                      ),
                  ],
                );
              },
            ),
            Text(
              inkBarText(current, math.max(0, after - tick), max, ghost: ghost),
              style: const TextStyle(
                fontFamily: InkFonts.display,
                fontSize: 10.5,
                height: 1,
                shadows: [Shadow(color: inkBlack, blurRadius: 2)],
                color: inkPaper,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Diagonal stripes over a rectangle (a weakening, poison's next tick, what a
/// guard soaks).
class _Hatch extends CustomPainter {
  const _Hatch(this.stripe, this.alpha, this.gap, {this.ground});

  final Color stripe;
  final double alpha;
  final double gap;

  /// A solid ground under the stripes, or none (the fill shows through).
  final Color? ground;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    if (ground != null) {
      canvas.drawRect(Offset.zero & size, Paint()..color = ground!);
    }
    final paint = Paint()
      ..color = stripe.withValues(alpha: alpha)
      ..strokeWidth = gap > 4 ? 2 : 1.5;
    for (var x = -size.height; x < size.width; x += gap) {
      canvas.drawLine(
        Offset(x, size.height),
        Offset(x + size.height, 0),
        paint,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Hatch old) =>
      old.stripe != stripe || old.alpha != alpha || old.gap != gap;
}
