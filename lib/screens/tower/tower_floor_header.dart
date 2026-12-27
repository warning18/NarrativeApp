// The floor's header as every step of the floor draws it (v2.10.120): the
// band, "Floor N of 30" and the coins (and the Heat), clear of the bookmark
// tabs. The skeleton, the door step and the floor's intro all use it, so the
// header is in the same place on both sides of a move and stays still while
// only the body under it changes.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/tower/tower_run.dart';
import '../../l10n/app_strings.dart';
import 'ink/ink_palette.dart';
import 'ink/ink_weather.dart' show InkSeasonBehind;
import 'tower_map_scrap.dart' show TowerMapScrapChip;
import 'tower_coin_view.dart' show TowerCoinChip, TowerNextLootChip;
import 'tower_discovery.dart';
import 'tower_vica.dart';
import 'tower_tabs_clear.dart';
import '../../data/tower/descent_map.dart' show descentDepths;
import 'tower_heat_view.dart' show TowerHeatChip;

class TowerFloorHeader extends ConsumerWidget {
  const TowerFloorHeader({
    super.key,
    required this.run,
    required this.floor,
    this.floorKey,
    this.extra = const [],
  });

  /// Lines under the chips (the door step's title, an Elite's warning), the
  /// page's whole width: they stand below the bookmarks' tags (#1881: a fixed
  /// gap for the tags broke « adversaire » at 320 px, French, 1.3x).
  final List<Widget> extra;

  final TowerRun run;
  final int floor;

  /// The key of the "Floor N of 30" text, for the screens that name it.
  final Key? floorKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final band = floor <= 10
        ? 1
        : floor <= 20
            ? 2
            : 3;
    final title = run.isDescent
        ? tr(
            ref,
            'descent_depth_short',
          ).replaceAll('{n}', '$floor').replaceAll('{max}', '$descentDepths')
        : tr(ref, 'tower_floor_of').replaceAll('{n}', '$floor');
    final bandName = tr(ref, 'tower_band_$band').toUpperCase();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TowerTabsClear(
          lines: [
            if (!run.isDescent)
              (
                bandName,
                theme.textTheme.labelMedium?.copyWith(
                  letterSpacing: 1.2,
                  color: inkGrey,
                ),
              ),
            (
              title,
              theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
          builder: (shrink) {
            Widget fit(Widget text) => InkSeasonBehind(
                  minWidth: 0,
                  tight: true,
                  child: shrink
                      ? FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: text,
                        )
                      : text,
                );
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!run.isDescent)
                  fit(
                    Text(
                      bandName,
                      maxLines: shrink ? 1 : null,
                      style: theme.textTheme.labelMedium?.copyWith(
                        letterSpacing: 1.2,
                        color: inkGrey,
                      ),
                    ),
                  ),
                fit(
                  Text(
                    title,
                    key: floorKey,
                    maxLines: shrink ? 1 : null,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      color: inkPaper,
                      fontWeight: FontWeight.w800,
                      shadows: const [Shadow(blurRadius: 8, color: inkBlack)],
                    ),
                  ),
                ),
              ],
            );
          },
          // The chips under the title, clear of the tags too (#1881).
          after: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Wrap(
                spacing: 8,
                children: [
                  if (towerShows(ref, 'gold'))
                    TowerVicaTarget(
                      id: 'gold',
                      child: TowerCoinChip(coins: run.coins),
                    ),
                  TowerNextLootChip(run: run),
                  TowerMapScrapChip(run: run),
                  if (run.heat > 0) TowerHeatChip(heat: run.heat),
                ],
              ),
            ],
          ),
        ),
        ...extra,
      ],
    );
  }
}
