// The Tower's sky (v2.10.53, UX-2): the weather the interface wears on a
// floor. Core's data has none (the Tower's fights run in a clear sky), so this
// is a look only: it changes no rule and no number. Deterministic from the
// run's seed and the floor, so a floor reads the same on every visit.
//
// The Lower Stairs (floors 1 to 10) are damp: rain, fog or nothing. The Middle
// Halls (11 to 20) are dry and burnt: dust, ash or fog. The Crown (21 to 30)
// keeps the Tower's old snow, with some ash and clear nights. A rain floor that
// is a Warden or Boss floor (every 5th, in the first band) is a storm; the
// Middle Halls' floors 15 and 20 are a sandstorm.
//
// The table itself is Core's since rules 13 (lib/data/tower/tower_weather.dart,
// towerSkyFor: the fight reads it there), the same skies byte for byte.
import 'package:flutter/foundation.dart' show visibleForTesting;

import '../../data/climate.dart' show WeatherKind;
import '../../data/tower/tower_run.dart' show TowerRun;
import '../../data/tower/tower_stranger.dart' show towerRunSkyOf;
import '../../data/tower/tower_tables.dart' show towerRulesLive;
import '../../data/tower/tower_weather.dart' show TowerSky, towerSkyFor;

export '../../data/tower/tower_weather.dart' show TowerSky;

/// Tests and pictures only: the sky of every floor.
@visibleForTesting
TowerSky? towerSkyOverride;

/// The sky of floor [floor] of the run with [seed], on the run's [rules]
/// (TowerRun.rules: in spells from rules 18, floor by floor before; null,
/// a new climb's).
/// [clearUntil]: the Hooded Stranger's weather charm (TowerRun.
/// skyClearUntil, rules 19): the floors up to it are clear.
TowerSky towerSkyOf(int seed, int floor, {int? rules, int clearUntil = 0}) =>
    towerSkyOverride ??
    (floor <= clearUntil
        ? const TowerSky(WeatherKind.clear)
        : towerSkyFor(seed, floor, rules: rules ?? towerRulesLive));

/// The sky of [floor] of [run] as the run plays it: the Stranger's charm, the
/// Descent's own sky from rules 32 (towerRunSkyOf), else the climb's. A look
/// with no run (a picture) takes the live rules' sky of seed 0.
TowerSky towerSkyOfRun(TowerRun? run, int floor) =>
    towerSkyOverride ??
    (run == null ? towerSkyOf(0, floor) : towerRunSkyOf(run, floor));

/// Whether a sky with no storm also shows a light fall over the whole screen
/// (a drizzle, ash flakes, dust motes) beside the pieces' own caps and wet.
bool towerDriftOn = true;

/// The sparks of a run's Heat: none on the plain climb, a few on Embers,
/// more on Smoke, the most on Flame.
int towerEmberCount(int heat) => switch (heat) {
      <= 0 => 0,
      1 => 6,
      2 => 14,
      _ => 26,
    };
