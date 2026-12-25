// The floor's steps and the fire scene below them (QA's L3 of 2.10.498):
// the steps' content never lies on the scene (the banner, the hero), and the
// banner's words show only in the room left between the two.
//
// The step area (the column right of the rail) knows where its content ends
// from its scroll view's metrics, whatever step is up; on a floor with the
// fire scene it ends just above the banner and its word, its content
// scrolling there when it is longer.
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';

/// Where the step's content ends on the screen (global), or null.
final ValueNotifier<double?> towerContentFoot = ValueNotifier<double?>(null);

/// The top of the fire scene's banner on the screen (global), or null.
final ValueNotifier<double?> towerSceneTop = ValueNotifier<double?>(null);

/// The room kept above the banner for its word ("Fight", "Go up").
const double towerSceneWordRoom = 22;

/// The step area: reports its content's foot and, over the fire scene
/// ([scene]), ends above the banner and its word.
/// The fade over the last lines of a step cut above the scene.
const double towerStepFade = 18;

class TowerStepRoom extends StatefulWidget {
  const TowerStepRoom({super.key, required this.scene, required this.child});

  final bool scene;
  final Widget child;

  @override
  State<TowerStepRoom> createState() => _TowerStepRoomState();
}

/// The height of the content inside the scroll view under [root]: a single
/// child's height, or the sum of a viewport's slivers (null when neither is
/// found).
double? _contentHeight(RenderObject root) {
  double? found;
  void visit(RenderObject o) {
    if (found != null) return;
    if (o is RenderViewportBase) {
      var sum = 0.0;
      o.visitChildren((c) {
        if (c is RenderSliver) sum += c.geometry?.scrollExtent ?? 0;
      });
      found = sum;
      return;
    }
    if (o.runtimeType.toString().contains('SingleChildViewport')) {
      o.visitChildren((c) {
        if (found == null && c is RenderBox && c.hasSize) {
          found = c.size.height;
        }
      });
      return;
    }
    o.visitChildren(visit);
  }

  visit(root);
  return found;
}

class _TowerStepRoomState extends State<TowerStepRoom> {
  double? _bottom;

  /// Whether more of the content waits below the view: its last lines fade
  /// out over [towerStepFade], as on the fight's "Enter battle" sheet, rather
  /// than being cut hard above the scene (505).
  bool _more = false;

  void _measure(Duration _) {
    if (!mounted) return;
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    final bottom = box.localToGlobal(Offset(0, box.size.height)).dy;
    if (bottom != _bottom) setState(() => _bottom = bottom);
  }

  bool _onScroll(ScrollNotification n) {
    if (n.depth != 0 || n.metrics.axis != Axis.vertical) return false;
    // Measured after the frame: a metrics notification can come in the
    // middle of a layout, when no size may be read.
    final from = n.context;
    final m = n.metrics;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (mounted && from != null && from.mounted) _footOf(from, m);
    });
    return false;
  }

  void _footOf(BuildContext from, ScrollMetrics m) {
    final view = from.findRenderObject() as RenderBox?;
    if (view == null || !view.attached || !view.hasSize) return;
    final top = view.localToGlobal(Offset.zero).dy;
    // The content's own height (a short one ends well above the view's
    // foot), else what the metrics say of a long one.
    final tall =
        _contentHeight(view) ?? (m.maxScrollExtent + m.viewportDimension);
    // The content's end, as it stands now (scrolled or not), and never
    // below what the view shows.
    final end = top + tall - m.pixels;
    final foot = math.min(end, top + m.viewportDimension);
    if (towerContentFoot.value != foot) towerContentFoot.value = foot;
    final more = m.pixels < m.maxScrollExtent - 0.5;
    if (more != _more) setState(() => _more = more);
  }

  @override
  void dispose() {
    Future.microtask(() => towerContentFoot.value = null);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    SchedulerBinding.instance.addPostFrameCallback(_measure);
    return NotificationListener<ScrollMetricsNotification>(
      onNotification: (n) => _onScroll(n.asScrollUpdate()),
      child: NotificationListener<ScrollNotification>(
        onNotification: _onScroll,
        child: ValueListenableBuilder<double?>(
          valueListenable: towerSceneTop,
          builder: (context, sceneTop, child) {
            final bottom = _bottom;
            final inset = widget.scene && sceneTop != null && bottom != null
                ? math.max(0.0, bottom - (sceneTop - towerSceneWordRoom))
                : 0.0;
            // Always in the tree (a wrapper that came and went would
            // rebuild the scroll view under it and lose its place).
            final fade = inset > 0 && _more;
            final faded = ShaderMask(
                key: const Key('tower_step_fade'),
                blendMode: BlendMode.dstIn,
                shaderCallback: (rect) => LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black,
                        fade ? Colors.transparent : Colors.black
                      ],
                      stops: [math.max(0, 1 - towerStepFade / rect.height), 1],
                    ).createShader(rect),
                child: child);
            return Padding(
                padding: EdgeInsets.only(bottom: inset), child: faded);
          },
          child: widget.child,
        ),
      ),
    );
  }
}
