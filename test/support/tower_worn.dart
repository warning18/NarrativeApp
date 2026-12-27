// A climb with every slot filled by its weakest piece: a piece of gear for an
// empty slot is worn without a question (#1944), so the tests of the question
// start from here.
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';

/// [run] (floor 1 won) wearing the weakest piece of each slot (by
/// towerGearScore), bought on floor 1.
TowerRun towerAllWorn(TowerRun run, TowerData data) {
  final weakest = <String, String>{};
  for (final MapEntry(:key, :value) in data.items.entries) {
    final slot = (value as Map)['equipSlot']?.toString() ?? '';
    if (slot.isEmpty) continue;
    final best = weakest[slot];
    if (best == null ||
        towerGearScore(key, data) < towerGearScore(best, data)) {
      weakest[slot] = key;
    }
  }
  return run.copyWith(
    stallExtra: {
      ...run.stallExtra,
      1: [
        for (final id in weakest.values)
          TowerReward(TowerRewardKind.gear, id: id),
      ],
    },
  );
}
