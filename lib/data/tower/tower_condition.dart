// The battlefield condition of a Tower floor, told before the fight (rules
// 29, the user's go: an Ambush, and the Dark, the High Ground and the Shrine
// the same way): drawn from the climb's seed, so the floor's sheet names the
// one the fight plays. Before rules 29 the fight rolls its own as it opens
// (fight_setup.dart), and nothing tells it.
import '../../combat/battlefield_condition.dart';
import 'tower_descent.dart' show descentConditionFor, descentNodeOf;
import 'tower_floors.dart';
import 'tower_run.dart';
import 'tower_tables.dart' show towerAmbushRollOf;
import 'tower_weather.dart' show towerStretchWeatherRules;

/// Whether [run]'s conditions are told before the fight.
/// A descent's, when begun with them told (TowerRun.descentConditionTold,
/// v2.10.541).
bool towerConditionTold(TowerRun run) => run.isDescent
    ? run.descentConditionTold
    : run.rules >= towerStretchWeatherRules;

/// The salt of a floor met again, times the setbacks taken.
const int towerRevisitSalt = 1000;

/// The index of [run]'s fight in a floor's streams (towerRandom's floor): its
/// floor, or on a floor met again (at or below TowerRun.crest) its floor
/// salted by the setbacks taken, so a refight is a fresh fight.
int towerFightDrawOf(TowerRun run) => run.floor <= run.crest
    ? run.floor + towerRevisitSalt * run.setbacks
    : run.floor;

/// The condition [run]'s fight of [floor] (towerFloorOf) is fought under, by
/// the odds the played fight rolls with (rollBattlefieldCondition: a quarter
/// of fights; no Ambush on floors 1 to 3; none on the calm first fight).
/// Null for none, and before rules 29.
BattlefieldCondition? towerConditionOf(TowerRun run, TowerFloor floor) {
  if (!towerConditionTold(run) || floor.calm) return null;
  if (floor.ambush) return BattlefieldCondition.ambush;
  // A descent's: its node's (descentNodeConditionOf).
  if (run.isDescent) {
    final node = descentNodeOf(run);
    return node == null ? null : descentConditionFor(run, node, floor);
  }
  return rollBattlefieldCondition(
      enemyCount: floor.enemyIds.length,
      random:
          towerRandom(run.seed, towerFightDrawOf(run), TowerStream.condition),
      ambush: towerAmbushRollOf(run.rules, floor.floor));
}
