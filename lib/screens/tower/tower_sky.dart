// The Tower's sky (v2.10.53, UX-2): the weather the interface wears on a
// floor. Core's data has none (the Tower's fights run in a clear sky), so this
// is a look only: it changes no rule and no number. Deterministic from the
// run's seed and the floor, so a floor reads the same on every visit.
//
// The Lower Stairs (floors 1 to 10) are damp: rain, fog or nothing. The Middle
// Halls (11 to 20) are dry and burnt: dust, ash or fog. The Crown (21 to 30)
// keeps the Tower's old snow, with some ash and clear nights. A rain floor that
// is a Warden or Boss floor (every 5th, in the first two bands) is a storm.
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show visibleForTesting;

import '../../data/climate.dart' show WeatherKind;

class TowerSky {
  const TowerSky(this.kind, {this.storm = false, this.fall = 0.6});

  final WeatherKind kind;

  /// Rain with wind gusts and a rare flash of lightning.
  final bool storm;

  /// How hard it falls, 0 to 1 (how fast the pieces' caps build).
  final double fall;
}

/// Tests and pictures only: the sky of every floor.
@visibleForTesting
TowerSky? towerSkyOverride;

/// The sky of floor [floor] of the run with [seed].
TowerSky towerSkyOf(int seed, int floor) {
  final forced = towerSkyOverride;
  if (forced != null) return forced;
  final roll = math.Random(seed * 7919 + floor * 104729).nextDouble();
  final band = floor <= 10
      ? 0
      : floor <= 20
          ? 1
          : 2;
  final fall = const [0.5, 0.75, 1.0][band];
  final WeatherKind kind;
  switch (band) {
    case 0:
      kind = roll < 0.4
          ? WeatherKind.rain
          : roll < 0.7
              ? WeatherKind.fog
              : WeatherKind.clear;
    case 1:
      kind = roll < 0.35
          ? WeatherKind.dust
          : roll < 0.7
              ? WeatherKind.ash
              : WeatherKind.fog;
    default:
      kind = roll < 0.6
          ? WeatherKind.snow
          : roll < 0.85
              ? WeatherKind.ash
              : WeatherKind.clear;
  }
  final storm = kind == WeatherKind.rain && band < 2 && floor % 5 == 0;
  return TowerSky(kind, storm: storm, fall: storm ? 1.0 : fall);
}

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
