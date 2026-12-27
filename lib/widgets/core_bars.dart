import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/icon_sizes.dart';
import '../theme/motion.dart';
import '../theme/palette.dart';

/// The shape of one pip of a calling's bar.
enum CorePip { dagger, flame, reticle }

/// One starter's state on a calling's bar: locked until its floor, ready
/// (still to use), used (this round, or this fight for Patience).
enum StarterState { locked, ready, used }

/// A starter's glyph on the bar: [icon] (a placeholder until Art draws it),
/// its [state] and, while locked, the [floor] that opens it.
class CoreStarterSpec {
  const CoreStarterSpec({
    required this.calling,
    required this.id,
    required this.icon,
    required this.state,
    this.floor,
  });

  final String calling;
  final String id;

  /// The fallback while the picture is missing.
  final IconData icon;
  final StarterState state;
  final int? floor;

  /// Art's picture of the starter ([size] 16 on the bar, 32 on the sheet).
  String assetOf({int size = 16}) =>
      'assets/visuals/starters/starter_${calling}_${id}_$size.png';
}

/// A starter's picture, pixels kept sharp; the placeholder icon if the file
/// is missing.
class CoreStarterPicture extends StatelessWidget {
  const CoreStarterPicture(this.spec, {super.key, this.size = 16});

  final CoreStarterSpec spec;
  final int size;

  @override
  Widget build(BuildContext context) => Image.asset(
        spec.assetOf(size: size),
        key: Key('starter_picture_${spec.id}_$size'),
        width: size.toDouble(),
        height: size.toDouble(),
        filterQuality: FilterQuality.none,
        errorBuilder: (_, __, ___) =>
            Icon(spec.icon, size: size <= 16 ? IconSize.inline : IconSize.s24),
      );
}

/// A calling's bar on the fight's bottom bar (the rogue's Edge, the
/// cleric's Fire, the ranger's Aim): [count] of [top] pips lit, a gold
/// bracket and [readyLabel] (with an optional [warn]) on a line below when full
/// and the starters as three glyphs with an (i) that opens their sheet.
class CoreBar extends StatelessWidget {
  const CoreBar({
    super.key,
    required this.title,
    required this.pip,
    required this.count,
    required this.top,
    required this.color,
    this.onDark = false,
    this.readyLabel,
    this.warn,
    this.captions = const [],
    this.showCount = false,
    this.starters = const [],
    this.onInfo,
  });

  final String title;
  final CorePip pip;
  final int count;
  final int top;
  final Color color;

  /// Drawn on a dark ground (the Tower's fight): the words lightened to read.
  final bool onDark;

  /// Shown, hot, while the bar is full.
  final String? readyLabel;

  /// A short warning while full (Aim: "a reroll scatters your Aim").
  final String? warn;

  /// Quiet lines under the bar while it is not full: what the bar does now
  /// (Fire) and which starters are ready, by name.
  final List<String> captions;

  /// Whether to write "n/top" after the pips (Fire's ten flames).
  final bool showCount;
  final List<CoreStarterSpec> starters;
  final VoidCallback? onInfo;

  bool get full => top > 0 && count >= top;

  @override
  Widget build(BuildContext context) {
    // The words in the calling's colour, lightened on a dark screen until they
    // read at 4.5:1 (QA #1731: Edge 2.7, Aim 3.3, Fire 3.9 before).
    final ink = coreReadable(context, color, onDark: onDark);
    final label = full ? readyLabel : null;
    final hint = [if (label != null) label, if (warn != null && full) warn!];
    final row = Row(
      key: Key('${title.toLowerCase()}_bar_row'),
      children: [
        Text(
          title.toUpperCase(),
          style: TextStyle(fontSize: 11, letterSpacing: 0.5, color: ink),
        ),
        const SizedBox(width: 6),
        Container(
          key: full ? const Key('core_bar_full_bracket') : null,
          padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 2),
          decoration: full
              ? BoxDecoration(
                  border: Border.all(color: Palette.goldDark),
                  borderRadius: BorderRadius.circular(6),
                )
              : null,
          child: pip == CorePip.flame
              ? _meter()
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [for (var i = 0; i < top; i++) _pip(i < count)],
                ),
        ),
        if (showCount) ...[
          const SizedBox(width: 5),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '$count',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextSpan(
                  text: '/$top',
                  style: TextStyle(
                    fontSize: 10,
                    color: onDark ? ink : color.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
            key: const Key('core_bar_count'),
            style: TextStyle(color: ink),
          ),
        ],
        if (starters.isNotEmpty) ...[
          const Spacer(),
          CoreStarterGlyphs(starters: starters, color: color, onTap: onInfo),
        ],
      ],
    );
    return Column(
      key: Key('${title.toLowerCase()}_bar'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        row,
        if (!full)
          for (final c in captions)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                c,
                key: const Key('core_bar_caption'),
                maxLines: 2,
                style: TextStyle(
                  fontSize: 10,
                  color: onDark ? ink : color.withValues(alpha: 0.85),
                ),
              ),
            ),
        if (hint.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text.rich(
              TextSpan(
                children: [
                  if (label != null)
                    TextSpan(
                      text: label,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Palette.flame.shade900,
                      ),
                    ),
                  if (label != null && warn != null && full)
                    const TextSpan(text: '  ·  '),
                  if (warn != null && full) TextSpan(text: warn),
                ],
              ),
              key: const Key('core_bar_label'),
              maxLines: 2,
              style: TextStyle(
                fontSize: 11,
                color: color.withValues(alpha: 0.85),
              ),
            ),
          ),
      ],
    );
  }

  /// Fire's cap follows the hero's health (Core's cap, the api's answer):
  /// a flame and a filling bar, the number beside it.
  Widget _meter() {
    // The cap is tens of points and a kindling face adds a handful: the bar
    // fills by the square root so the first flames show, and the number
    // leads ("3", then "/200" dimmed).
    final share = top <= 0 ? 0.0 : math.sqrt((count / top).clamp(0.0, 1.0));
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CustomPaint(
          size: const Size(8, 14),
          painter: _PipPainter(pip, true, color),
        ),
        const SizedBox(width: 4),
        Container(
          key: const Key('core_bar_meter'),
          width: 72,
          height: 8,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(4),
          ),
          alignment: Alignment.centerLeft,
          child: AnimatedContainer(
            duration: Motion.fast,
            width: 72 * share,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ),
      ],
    );
  }

  Widget _pip(bool on) {
    return AnimatedScale(
      scale: on ? 1 : 0.8,
      duration: Motion.fast,
      curve: Curves.easeOutBack,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 1.5),
        child: CustomPaint(
          size: Size(pip == CorePip.flame ? 8 : 12, 14),
          painter: _PipPainter(pip, on, color),
        ),
      ),
    );
  }
}

class _PipPainter extends CustomPainter {
  _PipPainter(this.pip, this.on, this.color);

  final CorePip pip;
  final bool on;
  final Color color;

  @override
  void paint(Canvas canvas, Size s) {
    final fill = Paint()
      ..color = on ? color : color.withValues(alpha: 0.14)
      ..style = PaintingStyle.fill;
    final line = Paint()
      ..color = on ? color : color.withValues(alpha: 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    final c = s.center(Offset.zero);
    switch (pip) {
      case CorePip.dagger:
        final p = Path()
          ..moveTo(c.dx, 0)
          ..lineTo(s.width, c.dy + 1)
          ..lineTo(c.dx, s.height - 2)
          ..lineTo(0, c.dy + 1)
          ..close();
        canvas.drawPath(p, fill);
      case CorePip.flame:
        final p = Path()
          ..moveTo(c.dx, 0)
          ..quadraticBezierTo(s.width, c.dy, s.width * 0.8, s.height)
          ..lineTo(s.width * 0.2, s.height)
          ..quadraticBezierTo(0, c.dy, c.dx, 0)
          ..close();
        canvas.drawPath(p, fill);
      case CorePip.reticle:
        canvas.drawCircle(c, 4.5, line);
        canvas.drawLine(Offset(c.dx - 6, c.dy), Offset(c.dx - 3, c.dy), line);
        canvas.drawLine(Offset(c.dx + 3, c.dy), Offset(c.dx + 6, c.dy), line);
        canvas.drawLine(Offset(c.dx, c.dy - 7), Offset(c.dx, c.dy - 3), line);
        canvas.drawLine(Offset(c.dx, c.dy + 3), Offset(c.dx, c.dy + 7), line);
        if (on) canvas.drawCircle(c, 1.4, fill);
    }
  }

  @override
  bool shouldRepaint(_PipPainter o) =>
      o.on != on || o.pip != pip || o.color != color;
}

/// A calling's three starters as small glyphs by the bar: dim with the
/// floor that opens it while locked, lit while ready, faded once used; a tap
/// opens the sheet that names them.
class CoreStarterGlyphs extends StatelessWidget {
  const CoreStarterGlyphs({
    super.key,
    required this.starters,
    required this.color,
    this.onTap,
  });

  final List<CoreStarterSpec> starters;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      key: const Key('core_starter_glyphs'),
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final s in starters)
              Padding(
                padding: const EdgeInsets.only(right: 4),
                child: _glyph(s),
              ),
            Icon(
              Icons.info_outline,
              size: IconSize.s16,
              color: color.withValues(alpha: 0.8),
            ),
          ],
        ),
      ),
    );
  }

  Widget _glyph(CoreStarterSpec s) {
    final locked = s.state == StarterState.locked;
    final used = s.state == StarterState.used;
    final c = locked ? Colors.grey.shade600 : color;
    return Container(
      key: Key('starter_${s.id}_${s.state.name}'),
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        color: c.withValues(alpha: used || locked ? 0.06 : 0.14),
        borderRadius: BorderRadius.circular(5),
        border: Border.all(
          color: c.withValues(alpha: used || locked ? 0.35 : 0.8),
        ),
      ),
      child: locked
          ? Center(
              child: Text(
                'F${s.floor ?? ''}',
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                  color: c,
                ),
              ),
            )
          : Opacity(
              opacity: used ? 0.35 : 1,
              child: Center(child: CoreStarterPicture(s)),
            ),
    );
  }
}

/// The darkest ground the calling bars sit on in the Tower (its bottom panel)
/// and the lightest dark one, to read against both.
const List<Color> _darkGrounds = [Color(0xFF101014), Color(0xFF2E2E36)];

double _luminance(Color c) => c.computeLuminance();

double _contrast(Color a, Color b) {
  final la = _luminance(a), lb = _luminance(b);
  final hi = la > lb ? la : lb, lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

/// [color] as words: on the Tower's dark ink fight ([onDark]), lightened (its
/// hue and saturation kept) until it reads at 4.5:1 against the dark grounds;
/// anywhere else (the story's fights, whatever the theme) as it is.
Color coreReadable(BuildContext context, Color color, {bool onDark = false}) {
  if (!onDark) return color;
  var hsl = HSLColor.fromColor(color.withValues(alpha: 1));
  Color now() => hsl.toColor();
  bool reads() => _darkGrounds.every((g) => _contrast(now(), g) >= 4.5);
  while (!reads() && hsl.lightness < 0.95) {
    hsl = hsl.withLightness((hsl.lightness + 0.02).clamp(0.0, 1.0));
  }
  return now();
}
