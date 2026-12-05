// The Tower's weather (rules 13, docs/proposals/tower-weather.md): the sky of
// each floor, and, on rules 13 with its switch on, what that sky does to the
// floor's fight, by the story's own rules.
//
// The sky (v2.10.53, UX-2's table, moved here from tower_sky.dart so the
// fight can read it; the same seed and floor give the same sky, byte for
// byte): the Lower Stairs (floors 1 to 10) are damp, rain, fog or nothing;
// the Middle Halls (11 to 20) dry and burnt, dust, ash or fog; the Crown (21
// to 30) snow, some ash and clear nights. A rain floor that is a Warden's or
// a Boss's (every 5th, in the first band) is a storm; the Middle Halls'
// floors 15 and 20 are a sandstorm.
//
// What it does (rules 13, [towerWeatherOn] when the climb began, kept in
// TowerRun.weather):
// - the sky's WeatherEffects (weather_effects.dart), as the day's sky in a
//   story fight: its element factors on every hit, both sides', and its
//   Perception penalty on reading the foes' intents;
// - a field anomaly (field_anomaly.dart) rolled as a story fight rolls one
//   (fieldAnomalyChance), on the ground that goes with the sky
//   ([towerWeatherStageOf]: rain the open fields, fog the reeds, dust the
//   dunes, ash the ashlands, snow the snowfields; a clear floor none), so
//   the sky's own anomalies come with it (flash_flood, thunderstorm,
//   downpour, fog_bank, sandstorm, ash_storm, whiteout…);
// - a storm floor's storm, certain: the rain storm of floors 5 and 10 is a
//   thunderstorm, the sandstorm of 15 and 20 a sandstorm, from the second
//   round for three ([towerStormAnomalyOf]);
// - none of the anomalies on an ambush floor (a story fight whose
//   circumstances are set rolls none either), the sky's effects all the
//   same.
// The anomaly is drawn from the run's own stream (TowerStream.weather), so
// the app's fight and the bot's meet the same one. Pure, as the rest of
// lib/data/tower/.

import 'dart:math' show Random;

import 'package:flutter/foundation.dart' show visibleForTesting;

import '../../combat/field_anomaly.dart';
import '../climate.dart' show WeatherKind;
import '../weather_effects.dart';
import 'tower_floors.dart';
import 'tower_hero.dart' show TowerData;
import 'tower_run.dart';

// ---------------------------------------------------------------------------
// The sky.

class TowerSky {
  const TowerSky(this.kind, {this.storm = false, this.fall = 0.6});

  final WeatherKind kind;

  /// A storm: with rain, wind gusts and a rare flash of lightning; with dust,
  /// a sandstorm (sand blown sideways, the same gusts, no lightning).
  final bool storm;

  /// A sandstorm: dust blown by the wind.
  bool get sandstorm => storm && kind == WeatherKind.dust;

  /// How hard it falls, 0 to 1 (how fast the pieces' caps build).
  final double fall;
}

/// The sky of floor [floor] of the run with [seed] (TowerRun.seed).
TowerSky towerSkyFor(int seed, int floor) {
  final roll = Random(seed * 7919 + floor * 104729).nextDouble();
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
  // The Middle Halls' Warden and Boss floors (15 and 20) are a sandstorm, the
  // dry twin of the rain storm: the dust is forced on them.
  if (band == 1 && floor % 5 == 0) {
    return const TowerSky(WeatherKind.dust, storm: true, fall: 1.0);
  }
  return TowerSky(kind, storm: storm, fall: storm ? 1.0 : fall);
}

// ---------------------------------------------------------------------------
// The switch.

/// The first rules whose fights the floor's sky plays in.
const int towerWeatherRules = 13;

/// The floors' weather in the app's fights: on for new climbs (the user's
/// decisions of 2 December 2026, QA's sweep clean, docs/qa/
/// tower-weather-2.10.101.md).
const bool towerWeatherRulesLive = true;

/// Tests and the simulator only: in place of [towerWeatherRulesLive]; null,
/// as it says.
@visibleForTesting
bool? towerWeatherOverride;

/// Whether a climb begun now on rules [towerWeatherRules] or more plays the
/// floors' weather (read once, by towerStart: TowerRun.weather).
bool get towerWeatherOn => towerWeatherOverride ?? towerWeatherRulesLive;

// ---------------------------------------------------------------------------
// The fight.

/// The ground a floor's anomaly is rolled on, by its sky: the stage whose
/// anomalies that sky brings in the story. Null (no anomaly) for a clear
/// floor.
FightStage? towerWeatherStageOf(WeatherKind kind) => switch (kind) {
      WeatherKind.rain => FightStage.fields,
      WeatherKind.fog => FightStage.reeds,
      WeatherKind.dust => FightStage.dunes,
      WeatherKind.ash => FightStage.ash,
      WeatherKind.snow => FightStage.snow,
      WeatherKind.clear || WeatherKind.cloud => null,
    };

/// The storms whose anomaly is certain on their floor ([towerStormAnomalyOf]);
/// a storm not named rolls its anomaly as its sky does.
const Set<String> towerCertainStorms = {'thunderstorm', 'sandstorm'};

/// Tests and the simulator only: in place of [towerCertainStorms].
@visibleForTesting
Set<String>? towerCertainStormsOverride;

/// The anomaly a storm floor's storm is: the rain storm a thunderstorm, the
/// sandstorm a sandstorm; null for a sky with no storm, or a storm not
/// among [towerCertainStorms].
String? towerStormAnomalyOf(TowerSky sky) {
  if (!sky.storm) return null;
  final id = sky.sandstorm ? 'sandstorm' : 'thunderstorm';
  return (towerCertainStormsOverride ?? towerCertainStorms).contains(id)
      ? id
      : null;
}

/// The retune's knob: the foes' scale under a sky on rules 13 (on top of
/// the rest, EncounterModifiers.difficultyMultiplier), by [towerSkyKeyOf];
/// a sky not named, ×1. The Crown's snow (Fire −25%, Ice +25%) took the
/// top with every unlock from 15.9 to 14.8 at Heat 0, its floors' deaths
/// from 8.9% to 10.1% a floor; ×0.98 on them brings the top back (15.96,
/// Heat 3 7.63 for 7.07), every calling within 2 points of rules 11
/// (docs/proposals/tower-weather.md).
const Map<String, double> towerWeatherFoeScale = {'snow': 0.98};

/// Tests and the simulator only: in place of [towerWeatherFoeScale].
@visibleForTesting
Map<String, double>? towerWeatherFoeScaleOverride;

/// The key of [sky] in [towerWeatherFoeScale]: 'storm' (a rain storm),
/// 'sandstorm', or the kind's name ('rain', 'snow'…).
String towerSkyKeyOf(TowerSky sky) => sky.sandstorm
    ? 'sandstorm'
    : sky.storm
        ? 'storm'
        : sky.kind.name;

/// What a floor's sky does to its fight on rules 13.
class TowerFightWeather {
  const TowerFightWeather({required this.sky, this.anomaly});

  final TowerSky sky;

  /// The foes' scale under this sky ([towerWeatherFoeScale]).
  double get foeScale =>
      (towerWeatherFoeScaleOverride ??
          towerWeatherFoeScale)[towerSkyKeyOf(sky)] ??
      1.0;

  /// The field anomaly the fight is set under (EncounterModifiers.
  /// forcedAnomaly); null, none.
  final FieldAnomalyPlan? anomaly;

  /// The sky's effects (EncounterModifiers.sky).
  WeatherEffects get effects => WeatherEffects.of(sky.kind);

  /// Whether the anomaly is the storm's, certain (a warden's or boss's
  /// storm floor): the screen before the fight may say it, as the sky
  /// says it; another floor's anomaly is the fight's surprise (its omen
  /// the round before).
  bool get stormCertain =>
      anomaly != null && towerStormAnomalyOf(sky) == anomaly!.anomaly.id;
}

/// The weather of floor [floor] of the run of [seed]; [ambush], a floor whose
/// foes strike first (TowerFloor.ambush): no anomaly there.
TowerFightWeather towerFightWeatherFor(int seed, int floor,
    {bool ambush = false}) {
  final sky = towerSkyFor(seed, floor);
  if (ambush) return TowerFightWeather(sky: sky);
  final random = towerRandom(seed, floor, TowerStream.weather);
  final storm = towerStormAnomalyOf(sky);
  if (storm != null) {
    return TowerFightWeather(
        sky: sky, anomaly: forcedFieldAnomaly(storm, random: random));
  }
  final stage = towerWeatherStageOf(sky.kind);
  return TowerFightWeather(
    sky: sky,
    anomaly: stage == null
        ? null
        : rollFieldAnomaly(stage: stage, sky: sky.kind, random: random),
  );
}

/// The weather [run]'s fight of [floor] (towerFloorOf) plays under: null
/// when the climb plays none (TowerRun.weather off, or rules before 13).
/// The sky is the floor the run stands on (the one the screen shows).
TowerFightWeather? towerFightWeatherOf(TowerRun run, TowerFloor floor) {
  if (!run.weather || run.rules < towerWeatherRules) return null;
  // The calm first fight: no anomaly, as an ambush's.
  return towerFightWeatherFor(run.seed, run.floor,
      ambush: floor.ambush || floor.calm);
}

/// What the screen before [run]'s fight shows of the floor's weather (UX's,
/// docs/proposals/tower-weather.md): the sky ([TowerFightWeather.sky]), what
/// it does ([TowerFightWeather.effects]: its effectKey, the sentence the
/// story's fight log gives, and its elementTags, the Journey chip's 'Fire
/// −30%'), and the storm's anomaly when it is certain
/// ([TowerFightWeather.stormCertain]). Null when the climb plays no weather
/// (the sky is then a look only, tower_sky.dart).
TowerFightWeather? towerFloorWeatherOf(TowerRun run, TowerData data) =>
    towerFightWeatherOf(run, towerFloorOf(run, data));
