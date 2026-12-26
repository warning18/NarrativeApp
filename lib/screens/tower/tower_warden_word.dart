// A Warden beaten gets its word (issue #1855): under "Floor 5 cleared", one
// line with what the Warden paid: its coins, and the marks it adds to the climb's count.
// It reads Core's numbers and sets none.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/tower/tower_hero.dart' show TowerData;
import '../../data/tower/tower_levelup_loot.dart' show towerFloorCoinsOf;
import '../../data/tower/tower_run.dart';
import '../../data/tower/tower_tables.dart';
import '../../l10n/app_strings.dart';
import 'ink/ink_palette.dart';

/// Whether [run] stands on a Warden's floor of the Tower it has just won.
bool towerWardenWordShows(TowerRun run) =>
    !run.isDescent &&
    run.floor >= 1 &&
    run.floor <= towerBudgets.length &&
    towerBudgetOf(run.floor).kind == TowerFloorKind.warden;

/// The marks the Warden's floor adds to the climb's count (its floor's and
/// the Warden's own, at the climb's Heat).
int towerWardenMarksOf(TowerRun run) =>
    towerMarksOf(run.floor, 0, heat: run.heat, rules: run.rules) -
    towerMarksOf(run.floor - 1, 0, heat: run.heat, rules: run.rules);

class TowerWardenWord extends ConsumerWidget {
  const TowerWardenWord({super.key, required this.run, required this.data});

  final TowerRun run;
  final TowerData data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!towerWardenWordShows(run)) return const SizedBox.shrink();
    final coins = towerFloorCoinsOf(run, data);
    final marks = towerWardenMarksOf(run);
    final line =
        tr(ref, coins > 0 ? 'tower_warden_beaten' : 'tower_warden_beaten_marks')
            .replaceAll('{coins}', '$coins')
            .replaceAll('{marks}', '$marks');
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      // One line at 360 dp: it shrinks before it breaks.
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Text(line,
            key: const Key('tower_warden_word'),
            maxLines: 1,
            style: Theme.of(context)
                .textTheme
                .titleSmall
                ?.copyWith(color: inkGold, fontWeight: FontWeight.w700)),
      ),
    );
  }
}
