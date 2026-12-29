// What the sky does to the play (v1.208, see climate.dart): rain and snow
// dampen fire and feed water and ice, the dry dust and ash feed fire and
// wind, fog and dust hide what an enemy is about to do, and bad weather
// makes the road likelier to hold something. The day's weather decides,
// not the moment's, so a fight or a road reads the same whenever it is
// looked at that day.
import 'climate.dart';

/// What the sky does to one hit's element: feeds it, dampens it, nothing.
enum WeatherMod { none, boosted, reduced }

class WeatherEffects {
  const WeatherEffects._({
    required this.kind,
    required this.factors,
    required this.perceptionPenalty,
    required this.roadOdds,
    this.storm = false,
    this.pair,
  });

  /// The Tower's sky from rules 29 (towerStretchWeatherRules): one good and
  /// one bad thing ([towerSkyPairs]) in place of the element factors, and
  /// nothing else: a storm adds no rule of its own there but its anomaly.
  /// A sky with no pair does nothing.
  factory WeatherEffects.towerPair(WeatherKind? kind) {
    final pair = towerSkyPairs[kind];
    if (kind == null || pair == null) return _none;
    return WeatherEffects._(
      kind: kind,
      factors: {if (pair.fire != 1) 'Fire': pair.fire},
      perceptionPenalty: pair.hides ? towerPairHides : 0,
      roadOdds: 1,
      pair: pair,
    );
  }

  /// The Tower's pair in play (rules 29); null, the element factors alone.
  final TowerSkyPair? pair;

  /// What the hero's healing is worth, in a fight (heal_rules.dart).
  double get healFactor => pair?.heal ?? 1;

  /// A strike of the hero's (an Attack or Skill face, never a spell) of
  /// [damage] under this sky.
  int strike(int damage) => _times(damage, pair?.strikes ?? 1);

  /// A foe's blow of [damage] under this sky.
  int foeBlow(int damage) => _times(damage, pair?.foes ?? 1);

  static int _times(int amount, double factor) => factor == 1 || amount <= 0
      ? amount
      : (amount * factor).round().clamp(1, amount * 2);

  final WeatherKind kind;

  /// A rain storm (a Tower storm floor's): it puts every Burn out each
  /// round (status_effect.dart's stormDouse, under its switch).
  final bool storm;

  /// How much a hit of each element deals, by the element as skills.json
  /// spells it ('Fire', 'Ice', 'Water', 'Electricity', 'Wind'…); 1 for
  /// any element not named.
  final Map<String, double> factors;

  /// Taken off the party's Perception when it reads an enemy's telegraph.
  final int perceptionPenalty;

  /// Multiplies the odds that a road holds an event.
  final double roadOdds;

  static const _none = WeatherEffects._(
    kind: WeatherKind.clear,
    factors: {},
    perceptionPenalty: 0,
    roadOdds: 1,
  );

  static const _rainStorm = WeatherEffects._(
    kind: WeatherKind.rain,
    factors: {'Fire': 0.7, 'Water': 1.2, 'Electricity': 1.2},
    perceptionPenalty: 1,
    roadOdds: 1.25,
    storm: true,
  );

  static const _snowStorm = WeatherEffects._(
    kind: WeatherKind.snow,
    factors: {'Fire': 0.75, 'Ice': 1.25},
    perceptionPenalty: 2,
    roadOdds: 1.4,
    storm: true,
  );

  /// The effects of a sky of [kind]; [storm], a storm under it (a rain
  /// storm or a snow storm differs: [storm] is set, the factors stay the
  /// sky's).
  static WeatherEffects of(WeatherKind? kind, {bool storm = false}) =>
      storm && kind == WeatherKind.rain
          ? _rainStorm
          : storm && kind == WeatherKind.snow
              ? _snowStorm
              : _of(kind);

  static WeatherEffects _of(WeatherKind? kind) => switch (kind) {
        WeatherKind.rain => const WeatherEffects._(
            kind: WeatherKind.rain,
            factors: {'Fire': 0.7, 'Water': 1.2, 'Electricity': 1.2},
            perceptionPenalty: 1,
            roadOdds: 1.25,
          ),
        WeatherKind.snow => const WeatherEffects._(
            kind: WeatherKind.snow,
            factors: {'Fire': 0.75, 'Ice': 1.25},
            perceptionPenalty: 2,
            roadOdds: 1.4,
          ),
        WeatherKind.fog => const WeatherEffects._(
            kind: WeatherKind.fog,
            factors: {'Fire': 0.9},
            perceptionPenalty: 5,
            roadOdds: 1.3,
          ),
        WeatherKind.dust => const WeatherEffects._(
            kind: WeatherKind.dust,
            factors: {'Fire': 1.15, 'Wind': 1.15, 'Water': 0.85},
            perceptionPenalty: 3,
            roadOdds: 1.3,
          ),
        WeatherKind.ash => const WeatherEffects._(
            kind: WeatherKind.ash,
            factors: {'Fire': 1.2, 'Wind': 1.1},
            perceptionPenalty: 3,
            roadOdds: 1.2,
          ),
        WeatherKind.cloud => const WeatherEffects._(
            kind: WeatherKind.cloud,
            factors: {},
            perceptionPenalty: 0,
            roadOdds: 1.05,
          ),
        _ => _none,
      };

  /// Whether this weather changes anything in a fight.
  bool get touchesFights =>
      factors.isNotEmpty || perceptionPenalty > 0 || pair != null;

  double factorFor(String element) => factors[element] ?? 1;

  /// Whether this sky feeds or dampens a hit of [element] ("Charged!",
  /// "Doused" on the fight's hit events).
  WeatherMod modFor(String element) {
    final factor = factorFor(element);
    return factor > 1
        ? WeatherMod.boosted
        : factor < 1
            ? WeatherMod.reduced
            : WeatherMod.none;
  }

  /// [damage] under this sky for a hit of [element].
  int damage(int damage, String element) {
    final factor = factorFor(element);
    if (factor == 1 || damage <= 0) return damage;
    return (damage * factor).round();
  }

  /// The string key of the line the fight log and the chip read: what this
  /// weather does ('weather_effect_rain'…), or null for nothing.
  /// Under the Tower's pairs, 'tower_weather_rain'…, whose {good} and {bad}
  /// are [TowerSkyPair.goodPercent] and [TowerSkyPair.badPercent].
  String? get effectKey => !touchesFights
      ? null
      : pair != null
          ? 'tower_weather_${kind.name}'
          : 'weather_effect_${kind.name}';

  /// The placeholders of [effectKey]'s sentence: none but under the Tower's
  /// pairs, whose percentages it says without their sign.
  Map<String, String> get effectArgs => pair == null
      ? const {}
      : {'good': '${pair!.good.$2.abs()}', 'bad': '${pair!.bad.$2.abs()}'};

  /// [sentence] ([effectKey]'s, translated) with its numbers.
  String fill(String sentence) => effectArgs.entries.fold(
        sentence,
        (text, arg) => text.replaceAll('{${arg.key}}', arg.value),
      );

  /// The short tags of the element factors, '−30 % Fire' style, in the
  /// elements' file spelling for the caller to translate.
  List<(String, int)> get elementTags => [
        for (final entry in factors.entries)
          (entry.key, ((entry.value - 1) * 100).round()),
      ];
}

/// What one of the Tower's skies gives and takes (rules 29): factors on the
/// hero's healing, its strikes, the foes' blows, and Fire (Burn included);
/// [hides], the foes' intents can't be read.
class TowerSkyPair {
  const TowerSkyPair({
    this.heal = 1,
    this.strikes = 1,
    this.foes = 1,
    this.fire = 1,
    this.hides = false,
  });

  final double heal;
  final double strikes;
  final double foes;
  final double fire;
  final bool hides;

  static int _percent(double factor) => ((factor - 1) * 100).round();

  /// The good thing: what it is, and its percentage (+15, or −5 for the
  /// foes' softer blows).
  (TowerSkyLever, int) get good => heal > 1
      ? (TowerSkyLever.healing, _percent(heal))
      : strikes > 1
          ? (TowerSkyLever.strikes, _percent(strikes))
          : (TowerSkyLever.foes, _percent(foes));

  /// The bad thing, likewise; 0 for the hidden intents.
  (TowerSkyLever, int) get bad => hides
      ? (TowerSkyLever.hidden, 0)
      : heal < 1
          ? (TowerSkyLever.healing, _percent(heal))
          : strikes < 1
              ? (TowerSkyLever.strikes, _percent(strikes))
              : fire < 1
                  ? (TowerSkyLever.fire, _percent(fire))
                  : (TowerSkyLever.foes, _percent(foes));
}

/// What a sky's good or bad thing touches.
enum TowerSkyLever { healing, strikes, foes, fire, hidden }

/// The Tower's pairs (rules 29), the ONE table to change: measured in
/// docs/simulation/weather-stretches.md, approved in December 2026.
const Map<WeatherKind, TowerSkyPair> towerSkyPairs = {
  WeatherKind.rain: TowerSkyPair(heal: 1.15, fire: 0.7),
  WeatherKind.fog: TowerSkyPair(foes: 0.95, hides: true),
  WeatherKind.dust: TowerSkyPair(strikes: 1.1, foes: 1.05),
  WeatherKind.ash: TowerSkyPair(strikes: 1.1, heal: 0.8),
  WeatherKind.snow: TowerSkyPair(foes: 0.95, strikes: 0.9),
};

/// What the fog takes off the hero's Perception (rules 29), as before.
const int towerPairHides = 5;
