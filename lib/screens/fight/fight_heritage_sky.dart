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
