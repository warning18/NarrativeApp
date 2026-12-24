// The bookmark tabs (Stats, Gear, Dice) hang over the top right of a Tower
// floor, 140 px in from the right edge of the page's content and 58 px down.
// A heading that would run under them (a long floor title on a 375 px phone,
// French on a 320 px one at 1.3x text) gives way: it shrinks to the room
// beside the tabs when that costs little, and starts below them when it would
// have to shrink a lot.
import 'package:flutter/material.dart';

/// How far in from the content's right edge the tabs reach.
const double towerTabsReach = 160;

/// How far down the tabs hang (a heading with no room beside them starts
/// below).
const double _towerTabsDrop = 58;

/// The widest a line of [text] in [style] runs on one line.
double _towerLineWidth(BuildContext context, String text, TextStyle? style) {
  final painter = TextPainter(
    text: TextSpan(
        text: text, style: DefaultTextStyle.of(context).style.merge(style)),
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
    BuildContext context, List<(String, TextStyle?)> lines, double maxWidth,
    {double minScale = 0.72}) {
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
  const TowerTabsClear(
      {super.key,
      required this.lines,
      required this.builder,
      this.after,
      this.centreBelow = false,
      this.minScale = 0.72,
      this.drop = _towerTabsDrop});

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
          return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                drawn,
                Padding(
                  padding: EdgeInsets.only(
                      right: fit == _TowerTabsFit.below ? 0 : towerTabsReach),
                  child: after,
                ),
              ]);
        },
      );
}
