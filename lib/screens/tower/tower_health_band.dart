// The hero's health as a thin read-only band over the steps where it matters
// (the doors, the pouches, the cards and the confirm; F2, docs/proposals/
// tower-transitions-flow.md): "Your health 24 / 29" and a red bar, drawn from
// towerHealthOf. Nothing here changes a run.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/tower/tower_change.dart' show towerHealthOf;
import '../../data/tower/tower_hero.dart' show TowerData;
import '../../data/tower/tower_run.dart';
import '../../l10n/app_strings.dart';
import 'ink/ink_palette.dart';
import 'tower_tabs_clear.dart';

class TowerHealthBand extends ConsumerWidget {
  const TowerHealthBand({super.key, required this.run, required this.data});

  final TowerRun run;
  final TowerData data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hp = towerHealthOf(run, data);
    final share = hp.max <= 0 ? 0.0 : (hp.current / hp.max).clamp(0.0, 1.0);
    final style = Theme.of(context).textTheme.labelMedium?.copyWith(
        color: inkPaper, fontWeight: FontWeight.w700, letterSpacing: 0.4);
    // Clear of the bookmark tabs at the top right (the band is not inside
    // the page's 16 px margin: the tabs' reach and that margin, and a gap).
    return Padding(
      key: const Key('tower_health_band'),
      padding: const EdgeInsets.fromLTRB(8, 4, towerTabsReach + 20, 2),
      child: SizedBox(
        height: 20,
        child: Stack(children: [
          Positioned.fill(
              child: DecoratedBox(
                  decoration: BoxDecoration(
                      color: inkBlack,
                      border: Border.all(color: inkSlate, width: 1.5)))),
          Positioned.fill(
              child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: share,
                  child: const ColoredBox(color: inkRed))),
          Positioned.fill(
              child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                  '${tr(ref, 'tower_your_health')}  ${hp.current} / ${hp.max}',
                  key: const Key('tower_health_band_text'),
                  maxLines: 1,
                  style: style),
            ),
          )),
        ]),
      ),
    );
  }
}
