import 'package:flutter/material.dart';

import 'overlay_place.dart';
import '../theme/motion.dart';
import '../theme/palette.dart';

/// Pops a small "+1 EDGE" chip over [anchor] (the hero's figure) each time
/// the calling's bar rises: Edge, Aim or Fire carved by a face as it lands.
/// It draws nothing itself; [listenable] fires on every change of the bar
/// and [value] reads it. A fall (a spent Edge, a scatter, a burn) pops
/// nothing. The chip rises and fades in 0.9 s and never takes a tap.
class CorePopHost extends StatefulWidget {
  const CorePopHost({
    super.key,
    required this.listenable,
    required this.value,
    required this.label,
    required this.color,
    required this.anchor,
    this.middle = false,
  });

  final Listenable listenable;
  final int Function() value;

  /// The calling's word ("EDGE", "AIM", "FIRE").
  final String label;
  final Color color;
  final GlobalKey anchor;

  /// Pop from the anchor's middle, not its top edge (a card standing in
  /// for a figure: its top is the panels' seam, 2.10.432).
  final bool middle;

  @override
  State<CorePopHost> createState() => _CorePopHostState();
}

class _CorePopHostState extends State<CorePopHost> {
  late int _last;

  @override
  void initState() {
    super.initState();
    _last = widget.value();
    widget.listenable.addListener(_changed);
  }

  @override
  void didUpdateWidget(covariant CorePopHost old) {
    super.didUpdateWidget(old);
    if (old.listenable != widget.listenable) {
      old.listenable.removeListener(_changed);
      widget.listenable.addListener(_changed);
    }
  }

  @override
  void dispose() {
    widget.listenable.removeListener(_changed);
    super.dispose();
  }

  void _changed() {
    final now = widget.value();
    final gain = now - _last;
    _last = now;
    if (gain > 0 && mounted) _pop(gain);
  }

  void _pop(int gain) {
    final box = widget.anchor.currentContext?.findRenderObject();
    final overlay = Overlay.maybeOf(context);
    if (box is! RenderBox || !box.attached || overlay == null) return;
    final at = toOverlay(
      context,
      box.localToGlobal(
        Offset(box.size.width / 2, widget.middle ? box.size.height / 2 : 0),
      ),
    );
    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => _PopChip(
        at: at,
        text: '+$gain ${widget.label}',
        color: widget.color,
        onDone: () => entry.remove(),
      ),
    );
    overlay.insert(entry);
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

class _PopChip extends StatefulWidget {
  const _PopChip({
    required this.at,
    required this.text,
    required this.color,
    required this.onDone,
  });

  final Offset at;
  final String text;
  final Color color;
  final VoidCallback onDone;

  @override
  State<_PopChip> createState() => _PopChipState();
}

class _PopChipState extends State<_PopChip>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: Motion.slow * 2,
  )..forward().whenComplete(widget.onDone);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: widget.at.dx - 40,
      top: widget.at.dy - 8,
      width: 80,
      child: IgnorePointer(
        child: Material(
          type: MaterialType.transparency,
          child: AnimatedBuilder(
            animation: _c,
            builder: (context, child) {
              final t = _c.value;
              final fade = t < 0.7 ? 1.0 : (1 - t) / 0.3;
              return Opacity(
                opacity: fade.clamp(0.0, 1.0),
                child: Transform.translate(
                  offset: Offset(0, -26 * Curves.easeOut.transform(t)),
                  child: child,
                ),
              );
            },
            child: Container(
              key: const Key('core_pop'),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
              decoration: BoxDecoration(
                color: widget.color,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Palette.apolloOutline, width: 1.5),
              ),
              child: Text(
                widget.text,
                textAlign: TextAlign.center,
                maxLines: 1,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Palette.apolloCream,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
