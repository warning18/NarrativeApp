// The troll's sky on the Roll button (2.10.565, the user's yes of 31 December
// 2026: the sky turns when the troll's face appears, in the middle of a turn).
// The sun or the moon stands in place of the die; when the sky turns, the old
// one turns away and the new one turns in, and one soft ring of the new sky's
// colour widens from it and fades: a quiet sign, on the button only, that
// covers nothing of the fight. Reduced motion: the icon only changes.
import 'package:flutter/material.dart';

import '../../theme/icon_sizes.dart';
import '../../theme/palette.dart' show Palette;

class HeritageSkyIcon extends StatefulWidget {
  const HeritageSkyIcon(
      {super.key,
      required this.night,
      required this.dayColour,
      required this.nightColour});

  final bool night;
  final Color dayColour, nightColour;

  @override
  State<HeritageSkyIcon> createState() => _HeritageSkyIconState();
}

class _HeritageSkyIconState extends State<HeritageSkyIcon>
    with SingleTickerProviderStateMixin {
  // A turn seen arriving, then the ring: a choreography of its own.
  late final _turn = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 900), value: 1);

  @override
  void didUpdateWidget(HeritageSkyIcon old) {
    super.didUpdateWidget(old);
    if (old.night != widget.night &&
        !MediaQuery.of(context).disableAnimations) {
      _turn.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  Widget _icon(bool night) => Icon(night ? Icons.dark_mode : Icons.wb_sunny,
      size: IconSize.s16, color: night ? widget.nightColour : widget.dayColour);

  @override
  Widget build(BuildContext context) {
    final night = widget.night;
    final colour = night ? widget.nightColour : widget.dayColour;
    return SizedBox.square(
        key: Key(night ? 'heritage_roll_night' : 'heritage_roll_day'),
        dimension: IconSize.s16,
        child: AnimatedBuilder(
            animation: _turn,
            builder: (context, _) {
              final t = _turn.value;
              if (t >= 1) return _icon(night);
              // The first half: the old sky turns away; the second: the new
              // one turns in. The ring widens over the whole turn.
              final swap = Curves.easeInOut.transform((t * 2).clamp(0.0, 1.0));
              final arrive =
                  Curves.easeOut.transform(((t - .5) * 2).clamp(0.0, 1.0));
              final ring = Curves.easeOut.transform(t);
              return Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    Positioned(
                        left: -12 * ring,
                        top: -12 * ring,
                        right: -12 * ring,
                        bottom: -12 * ring,
                        child: IgnorePointer(
                            child: DecoratedBox(
                                key: const Key('heritage_sky_turn'),
                                decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                        color: colour.withValues(
                                            alpha: .8 * (1 - ring)),
                                        width: 2))))),
                    if (t < .5)
                      Opacity(
                          opacity: 1 - swap,
                          child: Transform.rotate(
                              angle: swap * 1.6, child: _icon(!night)))
                    else
                      Opacity(
                          opacity: arrive,
                          child: Transform.rotate(
                              angle: (arrive - 1) * 1.6,
                              child: Transform.scale(
                                  scale: .6 + .4 * arrive,
                                  child: _icon(night)))),
                  ]);
            }));
  }
}

/// The troll's night over the scene's picture only (the user's yes of 31
/// December 2026; by day the scene stays as it is). An overlay blend: the
/// dark stone goes darker and bluer while the bright pixels (lanterns,
/// candles, a giant's flame) keep their light. One rectangle drawn with a
/// blend mode, no filter over the screen.
const Color _nightBlend = Color(0xFF1A2448);

/// The night over the scene's picture, below everything else on the page.
/// It fades in about a second when the sky turns (reduced motion: at once).
class HeritageSkyTint extends StatelessWidget {
  const HeritageSkyTint({super.key, required this.night});

  final bool night;

  @override
  Widget build(BuildContext context) => IgnorePointer(
      child: TweenAnimationBuilder<double>(
          tween: Tween(end: night ? 1 : 0),
          duration: MediaQuery.of(context).disableAnimations
              ? Duration.zero
              : const Duration(milliseconds: 1000),
          curve: Curves.easeInOut,
          builder: (context, t, _) {
            if (t <= 0) return const SizedBox.expand();
            Color at(double top) =>
                _nightBlend.withValues(alpha: (.35 + .4 * top) * t);
            return DecoratedBox(
                key: const Key('heritage_tint_night'),
                decoration: BoxDecoration(
                    backgroundBlendMode: BlendMode.overlay,
                    gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [at(1), at(.7), at(.35)],
                        stops: const [0, .55, 1])));
          }));
}

// The naga's swell on the Roll button (the user's yes of 1 January 2027): a
// small dark cup that fills with teal by level, in pixel steps, the level's
// digit on top; full, a pale crest. When it breaks it drops back to 1 and
// one teal ring widens from it, as the troll's sky does when it turns.
// Reduced motion: the cup only changes.
const Color heritageSwellTeal = Color(0xFF3FD0A8);
const Color _swellInside = Color(0xFF0B1114), _swellEdge = Color(0xFFBFD8D0);
const Color _swellDeep = Color(0xFF1E8F78), _swellCrest = Color(0xFFD8FFF0);
const Color _swellInk = Color(0xFF05080A), _swellDigit = Color(0xFFF4F1E0);

class HeritageSwellIcon extends StatefulWidget {
  const HeritageSwellIcon({super.key, required this.level});

  /// 1 to 4 (0: an empty cup).
  final int level;

  @override
  State<HeritageSwellIcon> createState() => _HeritageSwellIconState();
}

class _HeritageSwellIconState extends State<HeritageSwellIcon>
    with SingleTickerProviderStateMixin {
  late final _break = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 900), value: 1);

  @override
  void didUpdateWidget(HeritageSwellIcon old) {
    super.didUpdateWidget(old);
    if (widget.level < old.level && !MediaQuery.of(context).disableAnimations) {
      _break.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _break.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cup = Stack(alignment: Alignment.center, children: [
      Positioned.fill(child: CustomPaint(painter: _SwellPainter(widget.level))),
      // The digit keeps its size under large text: the cup does not grow.
      Text('${widget.level}',
          textScaler: TextScaler.noScaling,
          style: const TextStyle(
              fontSize: 12,
              height: 1,
              fontWeight: FontWeight.w700,
              color: _swellDigit,
              shadows: [
                Shadow(color: _swellInk, offset: Offset(1, 1)),
                Shadow(color: _swellInk, offset: Offset(-1, -1)),
                Shadow(color: _swellInk, offset: Offset(1, -1)),
                Shadow(color: _swellInk, offset: Offset(-1, 1)),
              ])),
    ]);
    return SizedBox.square(
        key: Key('heritage_swell_${widget.level}'),
        dimension: 18,
        child: AnimatedBuilder(
            animation: _break,
            child: cup,
            builder: (context, child) {
              final t = _break.value;
              if (t >= 1) return child!;
              final ring = Curves.easeOut.transform(t);
              return Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    Positioned(
                        left: -12 * ring,
                        top: -12 * ring,
                        right: -12 * ring,
                        bottom: -12 * ring,
                        child: IgnorePointer(
                            child: DecoratedBox(
                                key: const Key('heritage_swell_break'),
                                decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                        color: heritageSwellTeal.withValues(
                                            alpha: .8 * (1 - ring)),
                                        width: 2))))),
                    child!,
                  ]);
            }));
  }
}

class _SwellPainter extends CustomPainter {
  _SwellPainter(this.level);
  final int level;

  @override
  void paint(Canvas canvas, Size size) {
    final u = size.width / 9; // a 9 x 9 pixel cup
    void px(int x, int y, Color c, [int w = 1, int h = 1]) => canvas.drawRect(
        Rect.fromLTWH(x * u, y * u, w * u, h * u), Paint()..color = c);
    px(0, 0, _swellEdge, 9, 9);
    px(1, 1, _swellInside, 7, 7);
    final lv = level.clamp(0, 4);
    if (lv == 0) return;
    final rows = const [0, 2, 4, 5, 7][lv];
    final top = 8 - rows;
    px(1, top, heritageSwellTeal, 7, rows);
    px(1, 7, _swellDeep, 7, 1);
    // A pixel wave on the surface: one step up on the left.
    if (top > 1) px(1, top - 1, heritageSwellTeal, 3, 1);
    if (lv >= 4) px(1, top, _swellCrest, 7, 1);
  }

  @override
  bool shouldRepaint(_SwellPainter old) => old.level != level;
}

// The human's promise (the user's yes of 1 January 2027): a small pixel
// sword, the warrior's "I will strike"; struck through the turn it breaks.
const Color _swordBlade = Color(0xFFE8E0CC), _swordGuard = Color(0xFFD9A441);
const Color _swordHilt = Palette.woodLight, _swordStrike = Color(0xFFFF6B5E);

class HeritageSwordIcon extends StatelessWidget {
  const HeritageSwordIcon({super.key, this.struck = false, this.size = 16});

  final bool struck;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
      dimension: size, child: CustomPaint(painter: _SwordPainter(struck)));
}

class _SwordPainter extends CustomPainter {
  _SwordPainter(this.struck);
  final bool struck;

  @override
  void paint(Canvas canvas, Size size) {
    final u = size.width / 9;
    final blade = struck ? _swordBlade.withValues(alpha: .6) : _swordBlade;
    void px(int x, int y, Color c) =>
        canvas.drawRect(Rect.fromLTWH(x * u, y * u, u, u), Paint()..color = c);
    for (var k = 0; k < 5; k++) {
      px(8 - k, k, blade);
      px(7 - k, k, blade);
    }
    for (final (x, y) in [(1, 3), (2, 4), (3, 5), (4, 6)]) {
      px(x, y, _swordGuard);
    }
    px(2, 6, _swordHilt);
    px(1, 7, _swordHilt);
    px(0, 8, _swordGuard);
    if (struck) {
      canvas.drawLine(
          Offset.zero,
          Offset(size.width, size.height),
          Paint()
            ..color = _swordStrike
            ..strokeWidth = 2);
    }
  }

  @override
  bool shouldRepaint(_SwordPainter old) => old.struck != struck;
}
