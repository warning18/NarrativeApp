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

// The peoples' signs (PixelLab, one family of six, the user's word of
// 1 January 2027): 24 x 24 pictures in assets/visuals/signs, each with a
// struck-through twin. Drawn at a whole number of device pixels per picture
// pixel (about 17 dp on most phones), never smoothed; a file swapped changes
// the sign with no code.
const String heritageSignDir = 'assets/visuals/signs';

/// The sign [name] (sword, target, shield, hand, quill, wave), [broken] for
/// its struck-through twin, as near [size] dp as whole device pixels allow.
class HeritageSign extends StatelessWidget {
  const HeritageSign(this.name,
      {super.key, this.broken = false, this.size = 16});

  final String name;
  final bool broken;
  final double size;

  static const int _art = 24;

  /// The side in dp: [_art] picture pixels at a whole number of device
  /// pixels each, the one nearest [size] (at least one).
  static double sideOf(double size, double dpr) {
    final k = (size * dpr / _art).round().clamp(1, 8);
    return _art * k / dpr;
  }

  @override
  Widget build(BuildContext context) {
    final side = sideOf(size, MediaQuery.maybeDevicePixelRatioOf(context) ?? 1);
    return SizedBox.square(
        dimension: side,
        child: Image.asset(
            '$heritageSignDir/sign_$name${broken ? '_broken' : ''}.png',
            width: side,
            height: side,
            filterQuality: FilterQuality.none,
            isAntiAlias: false,
            gaplessPlayback: true,
            errorBuilder: (_, __, ___) => const SizedBox.shrink()));
  }
}

// The naga's swell on the Roll button (the user's yes of 1 January 2027): the
// wave cup with the level's digit beside it. When it breaks it drops back to
// 1 and one teal ring widens from it, as the troll's sky does when it turns.
// Reduced motion: the digit only changes.
const Color heritageSwellTeal = Palette.swellTeal;
const Color _swellInk = Color(0xFF05080A), _swellDigit = Color(0xFFF4F1E0);

class HeritageSwellIcon extends StatefulWidget {
  const HeritageSwellIcon(
      {super.key, required this.level, this.compact = false});

  /// 1 to 4 (0: no swell yet).
  final int level;

  /// The panel's badge (28 px): the digit on the cup's corner, not beside
  /// it, so the badge is no wider than the cup (QA's guard of 2.10.565).
  final bool compact;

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
    // The digit keeps its size under large text: the sign does not grow.
    final digit = Text('${widget.level}',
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
            ]));
    final cup = widget.compact
        ? Stack(clipBehavior: Clip.none, children: [
            const HeritageSign('wave', size: 16),
            Positioned(right: -1, bottom: -2, child: digit),
          ])
        : Row(mainAxisSize: MainAxisSize.min, children: [
            const HeritageSign('wave', size: 16),
            const SizedBox(width: 2),
            digit,
          ]);
    return KeyedSubtree(
        key: Key('heritage_swell_${widget.level}'),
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
                    child!,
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
                  ]);
            }));
  }
}

/// The warrior's promise, "I will strike": the sword; struck through the
/// turn it breaks.
class HeritageSwordIcon extends StatelessWidget {
  const HeritageSwordIcon({super.key, this.struck = false, this.size = 16});

  final bool struck;
  final double size;

  @override
  Widget build(BuildContext context) =>
      HeritageSign('sword', broken: struck, size: size);
}

/// The promise's sign by calling: the warrior's sword, the ranger's target
/// ("It will be you"), the rogue's shield ("No one will touch me"), the
/// cleric's open hand ("I will protect"), the mage's quill ("I will speak":
/// he speaks by writing).
class HeritagePromiseIcon extends StatelessWidget {
  const HeritagePromiseIcon(
      {super.key, required this.calling, this.struck = false, this.size = 16});

  final String? calling;
  final bool struck;
  final double size;

  @override
  Widget build(BuildContext context) => switch (calling) {
        'ranger' => HeritageSign('target', broken: struck, size: size),
        'rogue' => HeritageSign('shield', broken: struck, size: size),
        'cleric' => HeritageSign('hand', broken: struck, size: size),
        'mage' => HeritageSign('quill', broken: struck, size: size),
        _ => HeritageSwordIcon(struck: struck, size: size),
      };
}
