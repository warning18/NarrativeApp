// Whether the party reads the foes' dice on the floor about to be fought
// (v2.10.159, the playtest's "?" with no hint): at the landing the read is
// the hero's Perception against each foe's guile, as the fight buckets it
// (telegraphTierFor). True when at least one foe's die stays a plain "?".
import '../../combat/battlefield_condition.dart' show BattlefieldCondition;
import '../../combat/combat_engine.dart' show TelegraphTier, telegraphTierFor;
import '../../data/tower/tower_condition.dart' show towerConditionOf;
import '../../data/tower/tower_hero.dart';
import '../../data/tower/tower_run.dart';
import '../../data/tower/tower_tables.dart' show towerMovesAlwaysTold;
import '../../data/tower/tower_weather.dart' show towerFloorWeatherOf;

bool towerDiceUnreadable(TowerRun run, TowerData data) {
  final floor = towerFloorOf(run, data);
  // The variant: told unless the screen says it is hidden (a Dark floor, a
  // sky that hides the foes' moves).
  if (towerMovesAlwaysTold) {
    return towerConditionOf(run, floor) == BattlefieldCondition.dark ||
        (towerFloorWeatherOf(run, data)?.effects.pair?.hides ?? false);
  }
  final perception = towerHeroOf(run, data).perception;
  for (final id in floor.enemyIds) {
    final raw = data.enemies[id];
    final guile = raw is Map ? (raw['guile'] as num?)?.toInt() ?? 0 : 0;
    if (telegraphTierFor(perception, guile) == TelegraphTier.none) return true;
  }
  return false;
}
