// The rarity as a shadow round a card (v2.10.196, the user: "less neon, more
// shadowish"; "a small light coming from behind the card, to show rarity"; then
// "the same on the skill and gift cards and the cards in hand"): a smoky halo,
// dark toward the outside and tinted with the rarity's colour, low in
// saturation, with no bright rim line. Common (0) has none; uncommon (1) to
// legendary (4) are tinted; the legendary breathes slowly.
import 'package:flutter/material.dart';

import 'ink/ink_palette.dart';

/// The halo's tint for rarity [index] (0 common to 4 legendary), or null.
Color? towerHaloTint(int? index) => switch (index ?? 0) {
      <= 0 => null,
      1 => const Color(0xFF5E8A74),
      2 => const Color(0xFF3F6FB0),
      3 => const Color(0xFF7A4DB0),
      _ => const Color(0xFFB08430),
    };

/// The shadows of rarity [index] at strength [k] (1 is the rest, the
/// legendary breathes between 0.7 and 1).
List<BoxShadow> towerHaloShadows(int? index, [double k = 1]) {
  final tint = towerHaloTint(index);
  if (tint == null) return const [];
  return [
    // The smoke: dark and wide, darker toward the outside.
    BoxShadow(
      color: inkBlack.withValues(alpha: 0.5 * k),
      blurRadius: 40,
      spreadRadius: 2,
    ),
    // The tint: soft, no edge.
    BoxShadow(
      color: tint.withValues(alpha: 0.8 * k),
      blurRadius: 34,
      spreadRadius: 0,
    ),
    BoxShadow(
      color: tint.withValues(alpha: 0.3 * k),
      blurRadius: 56,
      spreadRadius: 2,
    ),
  ];
}

/// [child] with the halo of rarity [index] behind it.
class TowerHalo extends StatefulWidget {
  const TowerHalo({
    super.key,
    required this.index,
    required this.child,
    this.radius = 6,
  });

  final int? index;
  final Widget child;
  final double radius;

  @override
  State<TowerHalo> createState() => _TowerHaloState();
}

class _TowerHaloState extends State<TowerHalo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  );

  bool get _pulse => (widget.index ?? 0) >= 4;

  @override
  void initState() {
    super.initState();
    if (_pulse) _c.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(TowerHalo old) {
    super.didUpdateWidget(old);
    if (_pulse && !_c.isAnimating) {
      _c.repeat(reverse: true);
    } else if (!_pulse && _c.isAnimating) {
      _c.stop();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (towerHaloTint(widget.index) == null) return widget.child;
    // A pulsing halo repaints its shadow only: the piece inside keeps its
    // own layer, and the halo has its own over the page.
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _c,
        child: _pulse ? RepaintBoundary(child: widget.child) : widget.child,
        builder: (context, child) => DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.radius),
            boxShadow: towerHaloShadows(
              widget.index,
              _pulse ? 0.7 + 0.3 * _c.value : 1,
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}
