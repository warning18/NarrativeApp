// The Tower fight's passive marks (the user's pick, 2 Dec 2026): what the
// party reads of a foe's next blow, as an eye (closed, half open, open, open
// with its pupil), and the hero's odds, as three small plates (Dodge, Crit,
// Block). Both are drawn, never asked for: no tap to read them.
import '../../../widgets/tap_notice.dart' show tipStay;

import 'package:flutter/material.dart';

import '../../../combat/combat_engine.dart' show TelegraphTier;
import '../../../theme/stitched_ink.dart' show InkFonts;
import 'ink_palette.dart';

/// The eye of a foe's telegraph [tier]: closed (nothing read), half open (who
/// the blow falls on), open (and its kind), open with a pupil (all of it).
class InkEyeMark extends StatelessWidget {
  const InkEyeMark(this.tier, {super.key, this.tip});

  final TelegraphTier tier;

  /// What the eye says on a long press.
  final String? tip;

  @override
  Widget build(BuildContext context) {
    final eye = SizedBox(
      width: 26,
      height: 16,
      child: CustomPaint(painter: _EyePainter(tier)),
    );
    final t = tip;
    if (t == null) return eye;
    return Tooltip(
      message: t,
      triggerMode: TooltipTriggerMode.tap,
      showDuration: tipStay(const Duration(seconds: 5)),
      child: eye,
    );
  }
}

class _EyePainter extends CustomPainter {
  const _EyePainter(this.tier);

  final TelegraphTier tier;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final w = size.width / 2 - 1;
    final line = Paint()
      ..color = inkPaper
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeJoin = StrokeJoin.round;
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = inkBlack.withValues(alpha: 0.7),
    );
    switch (tier) {
      case TelegraphTier.none:
        // Closed: a lid, lashes down.
        canvas.drawPath(
          Path()
            ..moveTo(c.dx - w, c.dy - 1)
            ..quadraticBezierTo(c.dx, c.dy + 6, c.dx + w, c.dy - 1),
          line,
        );
      case TelegraphTier.target:
        // Half open: the lid over the lower half of an eye.
        canvas.drawPath(
          Path()
            ..moveTo(c.dx - w, c.dy)
            ..quadraticBezierTo(c.dx, c.dy + 6, c.dx + w, c.dy),
          line,
        );
        canvas.drawLine(Offset(c.dx - w, c.dy), Offset(c.dx + w, c.dy), line);
      case TelegraphTier.category:
      case TelegraphTier.full:
        final eyePath = Path()
          ..moveTo(c.dx - w, c.dy)
          ..quadraticBezierTo(c.dx, c.dy - 8, c.dx + w, c.dy)
          ..quadraticBezierTo(c.dx, c.dy + 8, c.dx - w, c.dy);
        canvas.drawPath(eyePath, line);
        if (tier == TelegraphTier.full) {
          canvas.drawCircle(c, 3, Paint()..color = inkPaper);
        }
    }
  }

  @override
  bool shouldRepaint(_EyePainter old) => old.tier != tier;
}

/// One of the hero's odds as a small plate: "Dodge 15%".
class InkOddsPip extends StatelessWidget {
  const InkOddsPip({
    super.key,
    required this.label,
    required this.percent,
    this.tip,
  });

  final String label;
  final int percent;
  final String? tip;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelSmall;
    final plate = Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
      decoration: BoxDecoration(
        color: inkBlack.withValues(alpha: 0.85),
        border: Border.all(color: inkSand),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: style?.copyWith(color: inkSand, fontSize: 9, height: 1.1),
          ),
          const SizedBox(width: 3),
          // The value in the body face: the pixel face's % is squeezed.
          Text(
            '$percent%',
            style: style?.copyWith(
              fontFamily: InkFonts.prose,
              color: inkPaper,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              height: 1.1,
            ),
          ),
        ],
      ),
    );
    final t = tip;
    if (t == null) return plate;
    return Tooltip(
      message: t,
      triggerMode: TooltipTriggerMode.tap,
      showDuration: tipStay(const Duration(seconds: 5)),
      child: plate,
    );
  }
}

/// The numbers inside a health bar in the Tower's ink (IMFell, the display
/// face): "89 / 89", or "18 » 11 / 18" with a blow ghosted on it. Only
/// characters that face has (it lacks the arrow and the minus).
String inkBarText(int current, int after, int maxValue, {bool ghost = false}) =>
    ghost ? '$current » $after / $maxValue' : '$current / $maxValue';

/// The ability a roll is made with, as a small plate ("CHA"): the stat shown
/// where it acts (the odds of a parley or a test). A tap says what it means:
/// by a tooltip, or by [onTap] where the plate stands in a sheet whose
/// overlay cannot place a tooltip (the event sheet over the snow).
class InkAbilityMark extends StatelessWidget {
  const InkAbilityMark({
    super.key,
    required this.label,
    required this.tip,
    this.small = false,
    this.onTap,
  });

  /// The ability's short name ("CHA").
  final String label;

  /// What it says ("Your Charisma counts in this roll.").
  final String tip;
  final bool small;

  /// Say the sentence another way than a tooltip.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final plate = Semantics(
      label: tip,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: small ? 4 : 6,
          vertical: small ? 0 : 1,
        ),
        decoration: BoxDecoration(
          color: inkBlack.withValues(alpha: 0.85),
          border: Border.all(color: inkGold),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: inkGold,
                fontSize: small ? 9 : 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.5,
                height: 1.2,
              ),
        ),
      ),
    );
    if (onTap != null) {
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: plate,
      );
    }
    return Tooltip(
      message: tip,
      triggerMode: TooltipTriggerMode.tap,
      showDuration: tipStay(const Duration(seconds: 5)),
      child: plate,
    );
  }
}
