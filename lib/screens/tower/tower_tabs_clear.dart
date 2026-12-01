// The bookmark tabs (Stats, Gear, Dice) hang over the top right of a Tower
// floor, 140 px in from the right edge of the page's content and 58 px down.
// A heading that would run under them (a long floor title on a 375 px phone,
// French on a 320 px one at 1.3x text) gives way: it shrinks to the room
// beside the tabs when that costs little, and starts below them when it would
// have to shrink a lot.
import 'package:flutter/material.dart';

/// How far in from the content's right edge the tabs reach.
const double towerTabsReach = 140;

/// How far down the tabs hang (a heading with no room beside them starts
/// below).
const double towerTabsDrop = 58;

/// The least width a wrapped heading may be left with beside the tabs; under
/// that it drops below them instead (the spoils' title, which wraps).
const double towerTabsMinRoom = 120;

/// The widest a line of [text] in [style] runs on one line.
double towerLineWidth(BuildContext context, String text, TextStyle? style) {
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

/// How [TowerTabsClear] gives way.
enum TowerTabsFit { beside, shrink, below }

/// [child] (the words at the top of the page) kept clear of the tabs. [lines]
/// are those words, to measure; [builder] draws them with `shrink` true when
/// each line must scale down to the room beside the tabs.
class TowerTabsClear extends StatelessWidget {
  const TowerTabsClear({super.key, required this.lines, required this.builder});

  final List<(String, TextStyle?)> lines;
  final Widget Function(bool shrink) builder;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, box) {
          final room = box.maxWidth - towerTabsReach;
          var worst = 1.0;
          for (final l in lines) {
            final need = towerLineWidth(context, l.$1, l.$2);
            if (need > room) worst = worst < room / need ? worst : room / need;
          }
          final fit = worst >= 1
              ? TowerTabsFit.beside
              : worst >= 0.72
                  ? TowerTabsFit.shrink
                  : TowerTabsFit.below;
          return Padding(
            padding: switch (fit) {
              TowerTabsFit.beside => EdgeInsets.zero,
              TowerTabsFit.shrink =>
                const EdgeInsets.only(right: towerTabsReach),
              TowerTabsFit.below => const EdgeInsets.only(top: towerTabsDrop),
            },
            child: builder(fit == TowerTabsFit.shrink),
          );
        },
      );
}
