import 'package:flutter/material.dart';

import '../theme/motion.dart';
import '../theme/palette.dart';

/// One frame flare for a class bar's big hit (the Carver's heavy blow, the
/// Inker's Edge strike, the Tracker's called shot): when [trigger] ticks, a
/// gold frame lights around [child], swells a few pixels and fades in
/// [Motion.slow]. No slash, no rays, nothing over the dice. With
/// [enabled] false (FAST, effects off) or reduced motion it draws nothing:
/// the last still frame of the flare is the bar as it is.
class PayoffFlare extends StatefulWidget {
  const PayoffFlare({
    super.key,
    required this.trigger,
    required this.child,
    this.enabled = true,
  });

  final Listenable trigger;
  final Widget child;
  final bool enabled;

  @override
  State<PayoffFlare> createState() => _PayoffFlareState();
}

class _PayoffFlareState extends State<PayoffFlare>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: Motion.slow,
  );

  @override
  void initState() {
    super.initState();
    widget.trigger.addListener(_fire);
  }

  @override
  void didUpdateWidget(covariant PayoffFlare old) {
    super.didUpdateWidget(old);
    if (old.trigger != widget.trigger) {
      old.trigger.removeListener(_fire);
      widget.trigger.addListener(_fire);
    }
  }

  @override
  void dispose() {
    widget.trigger.removeListener(_fire);
    _c.dispose();
    super.dispose();
  }

  void _fire() {
    if (!mounted || !widget.enabled) return;
    if (MediaQuery.maybeOf(context)?.disableAnimations ?? false) return;
    _c.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      child: widget.child,
      builder: (context, child) {
        final t = _c.value;
        if (!_c.isAnimating || t >= 1) return child!;
        final grow = 2 + 4 * Curves.easeOut.transform(t);
        return Stack(
          clipBehavior: Clip.none,
          children: [
            child!,
            Positioned(
              key: const Key('payoff_flare'),
              left: -grow,
              right: -grow,
              top: -grow,
              bottom: -grow,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: Palette.goldDark.withValues(alpha: 1 - t),
                      width: 2,
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
