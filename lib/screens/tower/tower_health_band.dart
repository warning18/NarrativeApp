// The hero's health as a thin read-only band over the steps where it matters
// (the doors, the pouches, the cards and the confirm; F2, docs/proposals/
// tower-transitions-flow.md): "Your health 24 / 29" and a red bar, drawn from
// towerHealthOf. Nothing here changes a run.
import '../../widgets/weather_holes.dart' show NoWeather;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/tower/tower_change.dart' show towerHealthOf;
import '../../data/tower/tower_hero.dart' show TowerData;
import '../../data/tower/tower_run.dart';
import '../../l10n/app_strings.dart';
import 'ink/ink_palette.dart';
import 'tower_tabs_clear.dart';

class TowerHealthBand extends ConsumerWidget {
  const TowerHealthBand({
    super.key,
    required this.run,
    required this.data,
    this.floor,
  });

  final TowerRun run;
  final TowerData data;

  /// The floor's number, small and gold before the bar, on a page without
  /// the rail (the card tables, as by the fire, 2.10.519); null: none.
  final int? floor;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      NoWeather(child: _build(context, ref));

  Widget _build(BuildContext context, WidgetRef ref) {
    final hp = towerHealthOf(run, data);
    final share = hp.max <= 0 ? 0.0 : (hp.current / hp.max).clamp(0.0, 1.0);
    final style = Theme.of(context).textTheme.labelMedium?.copyWith(
          color: inkPaper,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.4,
        );
    // Clear of the bookmark tabs at the top right (the band is not inside
    // the page's 16 px margin: the tabs' reach and that margin, and a gap).
    return Padding(
      key: const Key('tower_health_band'),
      padding: const EdgeInsets.fromLTRB(8, 4, towerTabsReach + 20, 2),
      child: Row(
        children: [
          if (floor != null) ...[
            // Its own small plate, the bar's height, clear of it.
            Container(
              key: const Key('tower_health_band_floor'),
              height: 20,
              constraints: const BoxConstraints(minWidth: 24),
              padding: const EdgeInsets.symmetric(horizontal: 5),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: inkBlack,
                border: Border.all(color: inkGold, width: 1.5),
              ),
              child: Text(
                '$floor',
                maxLines: 1,
                style: style?.copyWith(color: inkGold, fontSize: 12, height: 1),
              ),
            ),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: SizedBox(
              height: 20,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: inkBlack,
                        border: Border.all(color: inkSlate, width: 1.5),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: share,
                      child: const ColoredBox(color: inkRed),
                    ),
                  ),
                  Positioned.fill(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: LayoutBuilder(
                        builder: (context, box) {
                          // The label goes before the numbers would read under about 9 px
                          // (320 px phones beside the tabs, 2.10.417): "122 / 122" alone.
                          final numbers = '${hp.current} / ${hp.max}';
                          final full =
                              '${tr(ref, 'tower_your_health')}  $numbers';
                          final size = style?.fontSize ?? 12;
                          final scale =
                              box.maxWidth / _widthOf(context, full, style);
                          final text = scale * size >= 9 ? full : numbers;
                          return FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              text,
                              key: const Key('tower_health_band_text'),
                              maxLines: 1,
                              style: style,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// How wide [text] runs on one line in [style].
double _widthOf(BuildContext context, String text, TextStyle? style) {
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
  return width <= 0 ? 1 : width;
}
