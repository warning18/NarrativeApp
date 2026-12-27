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

/// What [run]'s stun rule times the health of every foe on its floor.
double towerStunFoeHealthOf(TowerRun run) =>
    !run.stunRule || run.floor < towerStunFoeHealthFrom
        ? 1.0
        : (run.isDescent
                ? descentStunFoeHealth
                : towerStunFoeHealth)[run.professionId] ??
            1.0;
