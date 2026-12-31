// The troll's sky on the Roll button (2.10.565, the user's yes of 31 December
// 2026: the sky turns when the troll's face appears, in the middle of a turn).
// The sun or the moon stands in place of the die; when the sky turns, the old
// one turns away and the new one turns in, and one soft ring of the new sky's
// colour widens from it and fades: a quiet sign, on the button only, that
// covers nothing of the fight. Reduced motion: the icon only changes.
import 'package:flutter/material.dart';

import '../../theme/icon_sizes.dart';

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

/// An option to show the user (31 December 2026), off: the troll's night
/// laid over the scene's picture only (by day the scene stays as it is).
/// An overlay blend: the dark stone goes darker and bluer while the bright
/// pixels (lanterns, candles, a giant's flame) keep their light. One
/// rectangle drawn with a blend mode, no filter over the screen.
bool heritageSkyTintOption = false;

/// Pictures only: the plain veil (the first try) in place of the blend.
bool heritageSkyTintPlainForTests = false;

const Color _nightBlend = Color(0xFF1A2448);
const Color _nightVeil = Color(0xFF14204A);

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
            final plain = heritageSkyTintPlainForTests;
            Color at(double top) => plain
                ? _nightVeil.withValues(alpha: .42 * top * t)
                : _nightBlend.withValues(alpha: (.35 + .4 * top) * t);
            return DecoratedBox(
                key: const Key('heritage_tint_night'),
                decoration: BoxDecoration(
                    backgroundBlendMode: plain ? null : BlendMode.overlay,
                    gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [at(1), at(.7), at(.35)],
                        stops: const [0, .55, 1])));
          }));
}
