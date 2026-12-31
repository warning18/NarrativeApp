// Rules 34, the stun rule (#1842; the user's yes of 27 December 2026).
//
// A round lost to a stun or a freeze is never followed by another: a stun or
// a freeze laid on the hero during the lost round falls off as the next one
// opens, and the hero plays it (they can be stunned again after). A careful
// climb lost two rounds in a row in 54% of cases, up to 10.
//
// The counterweight: from floor (or depth) 6 on, every foe has a little more
// health, by the hero's calling, so that wins stay where they were. Floors 1
// to 5 are untouched. The Descent has its own numbers.
//
// Begun with the climb (TowerRun.stunRule): one under way keeps its rules.
// The app's fight and the simulator read the same function and flag.
import 'tower_run.dart';

/// The first floor, or depth, whose foes carry the counterweight.
const int towerStunFoeHealthFrom = 6;

/// The foes' health times on a Tower climb, by the hero's calling.
const Map<String, double> towerStunFoeHealth = {
  'warrior': 1.02,
  'mage': 1.03,
  'rogue': 1.01,
  'cleric': 1.03,
  'ranger': 1.01,
};

/// The same in the Green Descent: the cleric's is lower.
const Map<String, double> descentStunFoeHealth = {
  'warrior': 1.02,
  'mage': 1.03,
  'rogue': 1.01,
  'cleric': 1.01,
  'ranger': 1.01,
};

/// Rules 38's counterweight (2.10.564, the user's choice of 30 December
/// 2026, "option 1"): on a Tower climb begun with the oaths
/// (TowerRun.oathTerms), from floor 6 on, every foe has this much more
/// health again, by the hero's calling, sworn or not. It brings the careful
/// mage, the careful cleric and the new player back under their limits; the
/// rogue's is unchanged. Old climbs and the Descent keep theirs.
const Map<String, double> towerOathFoeHealth = {
  'warrior': 1.03,
  'mage': 1.05,
  'rogue': 1.0,
  'cleric': 1.02,
  'ranger': 1.03,
};

/// What [run]'s stun rule times the health of every foe on its floor, and
/// rules 38's counterweight on top ([towerOathFoeHealth]).
double towerStunFoeHealthOf(TowerRun run) {
  if (run.floor < towerStunFoeHealthFrom) return 1.0;
  final stun = !run.stunRule
      ? 1.0
      : (run.isDescent
              ? descentStunFoeHealth
              : towerStunFoeHealth)[run.professionId] ??
          1.0;
  final oath = run.oathTerms && !run.isDescent
      ? towerOathFoeHealth[run.professionId] ?? 1.0
      : 1.0;
  return stun * oath;
}
