// The weather stays behind an open panel (the Tower's four tabs), as on the
// fight page: the panel says where it stands on the screen, and the floor's
// sky layer (tower_look.dart) leaves that rectangle out. A look only.
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

/// The open panel's rectangle on the screen, or null.
final ValueNotifier<Rect?> towerSkyHole = ValueNotifier<Rect?>(null);

/// Wraps an open panel: while it is built, the weather is not drawn over it.
class TowerSkyHole extends StatefulWidget {
  const TowerSkyHole({super.key, required this.child});

  final Widget child;

  @override
  State<TowerSkyHole> createState() => _TowerSkyHoleState();
}

class _TowerSkyHoleState extends State<TowerSkyHole> {
  final _key = GlobalKey();

  void _measure(Duration _) {
    if (!mounted) return;
    final box = _key.currentContext?.findRenderObject() as RenderBox?;
    if (box != null && box.hasSize) {
      final rect = box.localToGlobal(Offset.zero) & box.size;
      _mine = rect;
      if (towerSkyHole.value != rect) towerSkyHole.value = rect;
    }
  }

  Rect? _mine;

  @override
  void dispose() {
    // Cleared after the frame: a listener may not rebuild while the tree is
    // being torn down. Only its own rectangle (another panel may be up).
    final mine = _mine;
    Future.microtask(() {
      if (towerSkyHole.value == mine) towerSkyHole.value = null;
    });
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    SchedulerBinding.instance.addPostFrameCallback(_measure);
    return KeyedSubtree(key: _key, child: widget.child);
  }
}

/// [child] (the sky layer) drawn everywhere but over the open panel.
class TowerSkyBehindPanel extends StatelessWidget {
  const TowerSkyBehindPanel({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<Rect?>(
        valueListenable: towerSkyHole,
        builder: (context, hole, child) {
          if (hole == null) return child!;
          final box = context.findRenderObject() as RenderBox?;
          final origin = box != null && box.hasSize
              ? box.localToGlobal(Offset.zero)
              : Offset.zero;
          return ClipPath(clipper: _Hole(hole.shift(-origin)), child: child);
        },
        child: child,
      );
}

class _Hole extends CustomClipper<Path> {
  const _Hole(this.hole);

  final Rect hole;

  @override
  Path getClip(Size size) => Path.combine(
        PathOperation.difference,
        Path()..addRect(Offset.zero & size),
        Path()..addRect(hole),
      );

  @override
  bool shouldReclip(_Hole old) => old.hole != hole;
}
