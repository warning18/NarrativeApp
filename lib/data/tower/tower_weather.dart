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

import '../../combat/element_stacks.dart' show chillOn;
import '../../combat/field_anomaly.dart';
import '../climate.dart' show WeatherKind;
import '../weather_effects.dart';
import 'tower_floors.dart';
import 'tower_hero.dart' show TowerData;
import 'tower_run.dart';
import 'tower_tables.dart'
    show towerClearStartRules, towerForetoldSkyRules, towerRulesLive, towerTop;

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

/// The first rules whose sky comes in spells (v2.10.266, the user's "make
/// weather an occurrence, like events"): [towerSpellSkyFor]. A climb begun
/// on rules 17 or before keeps the floor-by-floor sky ([towerFloorSkyFor]).
const int towerWeatherSpellRules = 18;

/// The first rules whose sky holds for [towerSkyStretch] floors and changes
/// after each guardian (the user's "ideally weather is minimum for 5 floors
/// to let the user anticipate"), each sky giving one thing and taking
/// another (weather_effects.dart's towerSkyPairs), and whose battlefield
/// conditions are told before the fight (tower_condition.dart). A climb begun on rules 28
/// or before keeps its skies, and so does the Descent, capped at its own
/// rules (towerDescentRules).
const int towerStretchWeatherRules = 29;

/// The sky of floor [floor] of the run with [seed] (TowerRun.seed) on
/// [rules] (TowerRun.rules): in stretches from [towerStretchWeatherRules],
/// in spells from [towerWeatherSpellRules], floor by floor before.
TowerSky towerSkyFor(int seed, int floor, {int rules = towerRulesLive}) =>
    rules >= towerStretchWeatherRules
        ? towerStretchSkyFor(seed, floor,
            clearStart: rules >= towerClearStartRules)
        : rules >= towerWeatherSpellRules
            ? towerSpellSkyFor(seed, floor)
            : towerFloorSkyFor(seed, floor);

/// How many floors one sky holds on rules 29: a guardian closes each.
const int towerSkyStretch = 5;

/// The chance a stretch is clear.
const double towerStretchClear = 0.5;

/// The sky of floor [floor] of the run with [seed] in stretches; with
/// [clearStart] (rules 37) the first stretch clear.
TowerSky towerStretchSkyFor(int seed, int floor, {bool clearStart = false}) {
  final band = ((floor - 1) ~/ 10).clamp(0, 2);
  final kinds = towerStretchKindsOf(seed, clearStart: clearStart);
  final kind = kinds[((floor - 1) ~/ towerSkyStretch) % kinds.length];
  final storm = band < 2 &&
      floor % towerSkyStretch == 0 &&
      (kind == WeatherKind.rain || kind == WeatherKind.dust);
  return TowerSky(
    kind,
    storm: storm,
    fall: storm ? 1.0 : const [0.5, 0.75, 1.0][band],
  );
}

/// The kinds of the climb's six stretches in the run of [seed]: half of them
/// clear, the others among their band's kinds ([towerSpellPalettes]), never
/// the same weather twice running. With [clearStart] (rules 37) the first
/// is clear, the others drawn as before (the same seed, the same skies from
/// floor 6).
List<WeatherKind> towerStretchKindsOf(int seed, {bool clearStart = false}) {
  final random = Random(seed * 7919 + 424243);
  final kinds = <WeatherKind>[];
  while (kinds.length < towerTop ~/ towerSkyStretch) {
    if (random.nextDouble() < towerStretchClear) {
      kinds.add(WeatherKind.clear);
      continue;
    }
    final palette = {
      for (final e
          in towerSpellPalettes[kinds.length * towerSkyStretch ~/ 10].entries)
        if (kinds.isEmpty || e.key != kinds.last) e.key: e.value,
    };
    var roll = random.nextDouble() * palette.values.reduce((a, b) => a + b);
    var kind = palette.keys.last;
    for (final e in palette.entries) {
      roll -= e.value;
      if (roll <= 0) {
        kind = e.key;
        break;
      }
    }
    kinds.add(kind);
  }
  if (clearStart) kinds[0] = WeatherKind.clear;
  return kinds;
}

// The Descent's own sky (rules 32, #1831): a descent begun on rules 32 or
// later (TowerRun.descentUpdate) no longer takes the Tower's rules-16 sky
// by floor (its forced sandstorms on ordinary depths 15 and 20, its snow in
// the jungle from depth 21). One sky holds each stretch of six depths, a
// guardian closing it (6, 12, 18, 24); about half the stretches are clear;
// the same weather never twice running; the jungle's rain and mist only,
// wetter at the top and mistier in the deep; a thunderstorm only on a
// guardian's depth under rain; the Tower's pairs (rules 29).

/// Each Descent stretch's kinds, with their weights (rules 32).
const List<Map<WeatherKind, double>> descentSkyPalettes = [
  {WeatherKind.rain: 0.55, WeatherKind.fog: 0.45},
  {WeatherKind.rain: 0.50, WeatherKind.fog: 0.50},
  {WeatherKind.rain: 0.45, WeatherKind.fog: 0.55},
  {WeatherKind.rain: 0.40, WeatherKind.fog: 0.60},
];

/// The depths one Descent sky holds (rules 32): a guardian closes each.
const int descentSkyStretch = 6;

/// The kinds of the four stretches of the descent of [seed] (rules 32); with
/// [clearStart] (TowerRun.clearStart, rules 37) the first is clear, the
/// others as before.
List<WeatherKind> descentSkyKindsOf(int seed, {bool clearStart = false}) {
  final random = Random(seed * 6151 + 977);
  final kinds = <WeatherKind>[];
  for (var stretch = 0; stretch < descentSkyPalettes.length; stretch++) {
    if (random.nextDouble() < towerStretchClear) {
      kinds.add(WeatherKind.clear);
      continue;
    }
    final palette = {
      for (final e in descentSkyPalettes[stretch].entries)
        if (kinds.isEmpty || e.key != kinds.last) e.key: e.value,
    };
    var roll = random.nextDouble() * palette.values.reduce((a, b) => a + b);
    var kind = palette.keys.last;
    for (final e in palette.entries) {
      roll -= e.value;
      if (roll <= 0) {
        kind = e.key;
        break;
      }
    }
    kinds.add(kind);
  }
  if (clearStart) kinds[0] = WeatherKind.clear;
  return kinds;
}

/// The sky of [depth] in the descent of [seed] (rules 32): a thunderstorm on
/// a guardian's depth when its stretch is rain. [clearStart]: rules 37's
/// clear first stretch.
TowerSky descentSkyFor(int seed, int depth, {bool clearStart = false}) {
  final stretch = ((depth - 1) ~/ descentSkyStretch).clamp(
    0,
    descentSkyPalettes.length - 1,
  );
  final kind = descentSkyKindsOf(seed, clearStart: clearStart)[stretch];
  final storm = depth % descentSkyStretch == 0 && kind == WeatherKind.rain;
  return TowerSky(
    kind,
    storm: storm,
    fall: storm ? 1.0 : const [0.5, 0.6, 0.75, 0.9][stretch],
  );
}

/// The sky floor by floor (rules 13 to 17): each floor rolls its own.
TowerSky towerFloorSkyFor(int seed, int floor) {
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

// The spells (rules 18). Clear is the Tower's usual sky; weather comes as an
// occurrence, a spell of 2 or 3 floors of one kind, then at least one clear
// floor. Each climb draws, band by band, whether the band stays clear
// ([towerSpellBandClear]) and which one or two of its band's kinds it will
// see ([towerSpellPalettes], [towerSpellTwoKinds]), so the variety is from
// climb to climb, not inside one. The storms are no longer forced: a
// Warden's or Boss's floor of the first two bands is likelier to fall in a
// spell ([towerSpellStormStart] on the floor before it), and is a storm when
// that spell is rain (floors 5 and 10) or dust (15 and 20, a sandstorm).
// Measured over 20,000 seeds: about 60% of floors clear; a climb sees 2.4
// kinds on average (1 kind 15%, 2 38%, 3 34%, 4 10%); each band stays clear
// in a quarter of climbs; floors 5 and 10 a storm about 1 time in 5, floors
// 15 and 20 a sandstorm about 1 in 7.

/// Each band's kinds (the Lower Stairs damp, the Middle Halls dry and
/// burnt, the Crown snow and ash), with their weights.
const List<Map<WeatherKind, double>> towerSpellPalettes = [
  {WeatherKind.rain: 0.55, WeatherKind.fog: 0.45},
  {WeatherKind.dust: 0.40, WeatherKind.ash: 0.35, WeatherKind.fog: 0.25},
  {WeatherKind.snow: 0.65, WeatherKind.ash: 0.35},
];

/// The chance a band stays clear for the whole climb.
const double towerSpellBandClear = 0.25;

/// The chance a band's spells draw on two of its kinds instead of one.
const double towerSpellTwoKinds = 0.25;

/// The chance a clear floor starts a spell.
const double towerSpellStart = 0.45;

/// The chance on the floor before a Warden's or Boss's floor of the first
/// two bands (4, 9, 14, 19), so a spell covers it.
const double towerSpellStormStart = 0.7;

/// The sky of floor [floor] of the run with [seed] in spells: the same seed
/// and floor give the same sky.
TowerSky towerSpellSkyFor(int seed, int floor) {
  final band = floor <= 10
      ? 0
      : floor <= 20
          ? 1
          : 2;
  final kind = towerSpellBandOf(seed, band)[(floor - 1) % 10];
  final fall = const [0.5, 0.75, 1.0][band];
  if (kind == WeatherKind.clear) return TowerSky(kind, fall: fall);
  final storm = band < 2 &&
      floor % 5 == 0 &&
      (kind == WeatherKind.rain || kind == WeatherKind.dust);
  return TowerSky(kind, storm: storm, fall: storm ? 1.0 : fall);
}

/// The kinds of band [band]'s ten floors (0, the Lower Stairs, to 2, the
/// Crown) in the run of [seed]; WeatherKind.clear for a clear floor.
List<WeatherKind> towerSpellBandOf(int seed, int band) {
  final random = Random(seed * 7919 + band * 104729 + 31337);
  final floors = List.filled(10, WeatherKind.clear);
  if (random.nextDouble() < towerSpellBandClear) return floors;
  final palette = Map.of(towerSpellPalettes[band]);
  WeatherKind pick() {
    var roll = random.nextDouble() * palette.values.reduce((a, b) => a + b);
    for (final e in palette.entries) {
      roll -= e.value;
      if (roll <= 0) return e.key;
    }
    return palette.keys.last;
  }

  final kinds = [pick()];
  if (random.nextDouble() < towerSpellTwoKinds && palette.length > 1) {
    palette.remove(kinds.first);
    kinds.add(pick());
  }
  var at = 0;
  while (at < floors.length - 1) {
    final floor = band * 10 + at + 1;
    final chance = band < 2 && (floor + 1) % 5 == 0
        ? towerSpellStormStart
        : towerSpellStart;
    if (random.nextDouble() >= chance) {
      at++;
      continue;
    }
    final length = random.nextDouble() < 0.5 ? 2 : 3;
    final kind =
        kinds.length == 1 ? kinds.first : kinds[random.nextInt(kinds.length)];
    final end = (at + length).clamp(0, floors.length);
    for (var i = at; i < end; i++) {
      floors[i] = kind;
    }
    // At least one clear floor after a spell.
    at = end + 1;
  }
  return floors;
}

// ---------------------------------------------------------------------------
// The switch.

/// The first rules whose fights the floor's sky plays in.
const int towerWeatherRules = 13;

/// Tests and the simulator only: the floors' weather in the app's fights
/// forced on or off in place of its setting (on for new climbs: the user's
/// decisions of 2 December 2026, QA's sweep clean, docs/qa/
/// tower-weather-2.10.101.md); null, as it says.
@visibleForTesting
bool? towerWeatherOverride;

/// Whether a climb begun now on rules [towerWeatherRules] or more plays the
/// floors' weather (read once, by towerStart: TowerRun.weather). On, unless
/// [towerWeatherOverride] says otherwise.
bool get towerWeatherOn => towerWeatherOverride ?? true;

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
  const TowerFightWeather({
    required this.sky,
    this.anomaly,
    this.snowstorm = false,
    this.pairs = false,
  });

  final TowerSky sky;

  /// The sky gives and takes by the Tower's pairs (rules 29).
  final bool pairs;

  /// A snow storm (the Crown's wardens, floors 25 and 30, under snow): an Ice
  /// hit may freeze at once (element_stacks.dart). It storms only while
  /// [chillOn].
  final bool snowstorm;

  /// The foes' scale under this sky ([towerWeatherFoeScale]).
  double get foeScale => pairs
      ? 1.0
      : (towerWeatherFoeScaleOverride ?? towerWeatherFoeScale)[towerSkyKeyOf(
            sky,
          )] ??
          1.0;

  /// The field anomaly the fight is set under (EncounterModifiers.
  /// forcedAnomaly); null, none.
  final FieldAnomalyPlan? anomaly;

  /// The sky's effects (EncounterModifiers.sky).
  WeatherEffects get effects => pairs
      ? WeatherEffects.towerPair(sky.kind)
      : WeatherEffects.of(sky.kind, storm: sky.storm || (snowstorm && chillOn));

  /// Whether the anomaly is the storm's, certain (a warden's or boss's
  /// storm floor): the screen before the fight may say it, as the sky
  /// says it; another floor's anomaly is the fight's surprise (its omen
  /// the round before).
  bool get stormCertain =>
      anomaly != null && towerStormAnomalyOf(sky) == anomaly!.anomaly.id;
}

/// The Crown's warden floors that storm under snow (the user's
/// snowstorms: an Ice hit may freeze at once there, element_stacks.dart).
const Set<int> towerSnowstormFloors = {25, 30};

/// The weather of floor [floor] of the run of [seed]; [ambush], a floor whose
/// foes strike first (TowerFloor.ambush): no anomaly there. [descentSky]: a
/// descent on rules 32, its own sky ([descentSkyFor]). On rules 31
/// (towerForetoldSkyRules), or [foretold] (a descent begun since), an
/// ordinary floor rolls none either: only the storm's anomaly is left.
/// [clearStart]: a descent's clear first stretch (TowerRun.clearStart).
TowerFightWeather towerFightWeatherFor(
  int seed,
  int floor, {
  bool ambush = false,
  int rules = towerRulesLive,
  bool foretold = false,
  bool descentSky = false,
  bool clearStart = false,
}) {
  final sky = descentSky
      ? descentSkyFor(seed, floor, clearStart: clearStart)
      : towerSkyFor(seed, floor, rules: rules);
  final pairs = descentSky || rules >= towerStretchWeatherRules;
  // The Descent's own sky is foretold too: no anomaly but its storm.
  foretold = foretold || descentSky;
  final snowstorm =
      sky.kind == WeatherKind.snow && towerSnowstormFloors.contains(floor);
  if (ambush) {
    return TowerFightWeather(sky: sky, snowstorm: snowstorm, pairs: pairs);
  }
  final random = towerRandom(seed, floor, TowerStream.weather);
  final storm = towerStormAnomalyOf(sky);
  if (storm != null) {
    return TowerFightWeather(
      sky: sky,
      pairs: pairs,
      anomaly: forcedFieldAnomaly(storm, random: random),
    );
  }
  if (foretold || rules >= towerForetoldSkyRules) {
    return TowerFightWeather(sky: sky, pairs: pairs, snowstorm: snowstorm);
  }
  final stage = towerWeatherStageOf(sky.kind);
  return TowerFightWeather(
    sky: sky,
    pairs: pairs,
    snowstorm: snowstorm,
    anomaly: stage == null
        ? null
        : rollFieldAnomaly(stage: stage, sky: sky.kind, random: random),
  );
}

/// The weather [run]'s fight of [floor] (towerFloorOf) plays under: null
/// when the climb plays none (TowerRun.weather off, or rules before 13).
/// The sky is the floor the run stands on (the one the screen shows).
TowerFightWeather? towerFightWeatherOf(TowerRun run, TowerFloor floor) =>
    // The calm first fight: no anomaly, as an ambush's.
    towerRunWeatherAt(run, run.floor, ambush: floor.ambush || floor.calm);

/// The weather of floor [floor] of [run], the one it stands on or one ahead:
/// the one draw both the fight ([towerFightWeatherOf]) and the forecast
/// (tower_sky_news.dart) read. [ambush] as [towerFightWeatherFor]'s.
TowerFightWeather? towerRunWeatherAt(
  TowerRun run,
  int floor, {
  bool ambush = false,
}) {
  if (!run.weather || run.rules < towerWeatherRules) return null;
  // The Hooded Stranger's weather charm (rules 19): a clear floor, no
  // anomaly.
  if (floor <= run.skyClearUntil) {
    return const TowerFightWeather(sky: TowerSky(WeatherKind.clear));
  }
  return towerFightWeatherFor(
    run.seed,
    floor,
    ambush: ambush,
    rules: run.rules,
    foretold: run.descentForetold,
    descentSky: run.descentUpdate,
    clearStart: run.clearStart,
  );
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
