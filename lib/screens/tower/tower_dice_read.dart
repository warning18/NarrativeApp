// Whether the party reads the foes' dice on the floor about to be fought
// (v2.10.159, the playtest's "?" with no hint): at the landing the read is
// the hero's Perception against each foe's guile, as the fight buckets it
// (telegraphTierFor). True when at least one foe's die stays a plain "?".
import '../../combat/combat_engine.dart' show TelegraphTier, telegraphTierFor;
import '../../data/tower/tower_hero.dart';
import '../../data/tower/tower_run.dart';

bool towerDiceUnreadable(TowerRun run, TowerData data) {
  final floor = towerFloorOf(run, data);
  final perception = towerHeroOf(run, data).perception;
  for (final id in floor.enemyIds) {
    final raw = data.enemies[id];
    final guile = raw is Map ? (raw['guile'] as num?)?.toInt() ?? 0 : 0;
    if (telegraphTierFor(perception, guile) == TelegraphTier.none) return true;
  }
  return false;
}
