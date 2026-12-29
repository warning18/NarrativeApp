// The bookmark tabs (Stats, Gear, Dice) hang over the top right of a Tower
// floor, 140 px in from the right edge of the page's content and 58 px down.
// A heading that would run under them (a long floor title on a 375 px phone,
// French on a 320 px one at 1.3x text) gives way: it shrinks to the room
// beside the tabs when that costs little, and starts below them when it would
// have to shrink a lot.
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../../theme/palette.dart' show Palette;

/// How far in from the content's right edge the tabs reach.
const double towerTabsReach = 160;

/// How far down the tabs hang (a heading with no room beside them starts
/// below).
const double _towerTabsDrop = 58;

/// The widest a line of [text] in [style] runs on one line.
double _towerLineWidth(BuildContext context, String text, TextStyle? style) {
  final painter = TextPainter(
    text: TextSpan(
      text: text,
      style: DefaultTextStyle.of(context).style.merge(style),
    ),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
    maxLines: 1,
  )..layout();
  final width = painter.width;
  painter.dispose();
  return width;
}

/// Whether [lines] start below the tabs in a box [maxWidth] wide (they would
/// have to shrink under [minScale] beside them), as [TowerTabsClear] decides.
bool towerTabsBelow(
  BuildContext context,
  List<(String, TextStyle?)> lines,
  double maxWidth, {
  double minScale = 0.72,
}) {
  final room = maxWidth - towerTabsReach;
  for (final l in lines) {
    final need = _towerLineWidth(context, l.$1, l.$2);
    if (need > room && room / need < minScale) return true;
  }
  return false;
}

/// How [TowerTabsClear] gives way.
enum _TowerTabsFit { beside, shrink, below }

/// [child] (the words at the top of the page) kept clear of the tabs. [lines]
/// are those words, to measure; [builder] draws them with `shrink` true when
/// each line must scale down to the room beside the tabs.
class TowerTabsClear extends StatelessWidget {
  const TowerTabsClear({
    super.key,
    required this.lines,
    required this.builder,
    this.after,
    this.centreBelow = false,
    this.minScale = 0.72,
    this.drop = _towerTabsDrop,
  });

  /// Drawn under the lines (a floor's chips: coins, next loot, heat), kept
  /// clear of the tabs while the lines stand beside them (#1881).
  final Widget? after;

  /// Whether the lines stand centred once they go below the tabs (the
  /// pantheon's title over its temple).
  final bool centreBelow;

  final List<(String, TextStyle?)> lines;
  final Widget Function(bool shrink) builder;

  /// The smallest scale a line may shrink to beside the tabs before the words
  /// go below them. A cleared floor's title shrinks further (0.35): below the
  /// tabs, it would push the table and its Take button down (2.10.417);
  /// 0.35 keeps it at about body size at 320 px and 1.3x text.
  final double minScale;

  /// How far down the words start when they go below the tabs: less where
  /// something already stands above them (a cleared floor's health band).
  final double drop;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, box) {
          final room = box.maxWidth - towerTabsReach;
          var worst = 1.0;
          for (final l in lines) {
            final need = _towerLineWidth(context, l.$1, l.$2);
            if (need > room) worst = worst < room / need ? worst : room / need;
          }
          final fit = worst >= 1
              ? _TowerTabsFit.beside
              : worst >= minScale
                  ? _TowerTabsFit.shrink
                  : _TowerTabsFit.below;
          final drawn = Padding(
            padding: switch (fit) {
              _TowerTabsFit.beside => EdgeInsets.zero,
              _TowerTabsFit.shrink =>
                const EdgeInsets.only(right: towerTabsReach),
              _TowerTabsFit.below => EdgeInsets.only(top: drop),
            },
            child: centreBelow && fit == _TowerTabsFit.below
                ? Center(child: builder(false))
                : builder(fit == _TowerTabsFit.shrink),
          );
          if (after == null) return drawn;
          // The chips on one line at the page's width: under the lines, and
          // never higher than the tabs' foot while the lines stand beside
          // them (a chip squeezed beside the tabs broke onto two lines).
          return _UnderTabs(
            drop: fit == _TowerTabsFit.below ? 0 : drop,
            children: [drawn, after!],
          );
        },
      );
}

/// [children]'s first (the lines) at the top, its second (the chips) under
/// it at the full width, no higher than [drop] (the tabs' foot).
class _UnderTabs extends MultiChildRenderObjectWidget {
  const _UnderTabs({required this.drop, required super.children});

  final double drop;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderUnderTabs(drop);

  @override
  void updateRenderObject(BuildContext context, _RenderUnderTabs renderObject) {
    renderObject.drop = drop;
  }
}

class _UnderTabsData extends ContainerBoxParentData<RenderBox> {}

class _RenderUnderTabs extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _UnderTabsData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _UnderTabsData> {
  _RenderUnderTabs(this._drop);

  double _drop;
  set drop(double value) {
    if (value == _drop) return;
    _drop = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _UnderTabsData) {
      child.parentData = _UnderTabsData();
    }
  }

  @override
  void performLayout() {
    final width = constraints.maxWidth;
    final lines = firstChild!;
    final chips = childAfter(lines)!;
    final loose = BoxConstraints(maxWidth: width);
    lines.layout(
      BoxConstraints(minWidth: width, maxWidth: width),
      parentUsesSize: true,
    );
    chips.layout(loose, parentUsesSize: true);
    final top = lines.size.height > _drop ? lines.size.height : _drop;
    (lines.parentData! as _UnderTabsData).offset = Offset.zero;
    (chips.parentData! as _UnderTabsData).offset = Offset(0, top);
    size = constraints.constrain(Size(width, top + chips.size.height));
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}

/// [child] with its top [hang] pixels fading to nothing while [on] (a page
/// scrolled under the bookmarks' tags, #1881). Always in the tree, so
/// turning the fade on or off keeps the page's scroll where it is.
class TowerTabsFade extends SingleChildRenderObjectWidget {
  const TowerTabsFade({
    super.key,
    required this.on,
    required this.hang,
    super.child,
  });

  final bool on;
  final double hang;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderTabsFade(on, hang);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderTabsFade)
      ..on = on
      ..hang = hang;
  }
}

class _RenderTabsFade extends RenderProxyBox {
  _RenderTabsFade(this._on, this._hang);

  bool _on;
  bool get on => _on;
  set on(bool value) {
    if (value == _on) return;
    _on = value;
    markNeedsCompositingBitsUpdate();
    markNeedsPaint();
  }

  double _hang;
  set hang(double value) {
    if (value == _hang) return;
    _hang = value;
    markNeedsPaint();
  }

  @override
  bool get alwaysNeedsCompositing => child != null && _on;

  @override
  ShaderMaskLayer? get layer => super.layer as ShaderMaskLayer?;

  @override
  void paint(PaintingContext context, Offset offset) {
    if (child == null || !_on || size.height <= 0) {
      layer = null;
      super.paint(context, offset);
      return;
    }
    final shader = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      stops: [0, (_hang / size.height).clamp(0.0, 1.0)],
      colors: const [Palette.clear, Palette.black],
    ).createShader(Offset.zero & size);
    layer ??= ShaderMaskLayer();
    layer!
      ..shader = shader
      ..maskRect = offset & size
      ..blendMode = BlendMode.dstIn;
    context.pushLayer(layer!, super.paint, offset);
  }
}
