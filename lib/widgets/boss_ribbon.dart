import 'package:flutter/material.dart';

import '../screens/tower/ink/ink_palette.dart' show inkGold, inkRed;
import '../theme/motion.dart';
import '../theme/stitched_ink.dart' show inkDisplay;

/// The one small ribbon a beaten boss leaves at its plate's place ("BOSS
/// VAINCU"): it unrolls once and stays. Reduced motion or [still]: already
/// there.
class BossRibbon extends StatelessWidget {
  const BossRibbon({
    super.key,
    required this.word,
    this.still = false,
    this.delay = Duration.zero,
  });

  final String word;
  final bool still;

  /// How long the figure crumbles before the ribbon unrolls.
  final Duration delay;

  @override
  Widget build(BuildContext context) {
    final reduced =
        still || (MediaQuery.maybeOf(context)?.disableAnimations ?? false);
    final ribbon = Container(
      key: const Key('boss_ribbon'),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
      decoration: const BoxDecoration(
        color: inkRed,
        border: Border.symmetric(
          horizontal: BorderSide(color: inkGold, width: 2),
        ),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          word,
          maxLines: 1,
          style: inkDisplay(14, inkGold).copyWith(letterSpacing: 1.5),
        ),
      ),
    );
    if (reduced) return ribbon;
    final total = delay + Motion.base;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: total,
      curve: Interval(
        delay.inMilliseconds / total.inMilliseconds,
        1,
        curve: Curves.easeOut,
      ),
      builder: (context, v, child) => Opacity(
        opacity: v,
        child: ClipRect(
          child: Align(
            alignment: Alignment.center,
            widthFactor: v,
            child: child,
          ),
        ),
      ),
      child: ribbon,
    );
  }
}
