// The Tower's weather as the player can foresee it (rules 29): the sky of the
// floor, the last floor it holds, what comes next, and what each gives and
// takes. For the route, the floor's sheet and the fire. Read-only.
import '../climate.dart' show WeatherKind;
import '../weather_effects.dart' show TowerSkyPair, towerSkyPairs;
import 'descent_map.dart' show descentDepths;
import 'tower_run.dart';
import 'tower_tables.dart' show towerTop;
import 'tower_weather.dart' show towerRunWeatherAt, towerStretchWeatherRules;

/// A guardian's storm the player can foresee, as its fight will play it.
class TowerStormAhead {
  const TowerStormAhead(
      {required this.floor,
      required this.id,
      required this.onset,
      required this.last,
      required this.percent});

  /// The guardian's floor.
  final int floor;

  /// The anomaly's id: 'thunderstorm' or 'sandstorm' (its name, the string
  /// `anomaly_<id>`).
  final String id;

  /// The rounds it breaks on and lasts to.
  final int onset;
  final int last;

  /// The share of max health it takes each round, in percent (the {n} of
  /// `tower_storm_<id>`).
  final int percent;
}

/// One sky over the climb's floors [from] to [until].
class TowerSkySpan {
  const TowerSkySpan(
      {required this.kind,
      required this.from,
      required this.until,
      this.storm});

  /// The sky; WeatherKind.clear, nothing to say.
  final WeatherKind kind;
  final int from;
  final int until;

  /// The storm its guardian's floor is, certain (rain on floors 5 and 10,
  /// dust on 15 and 20); null, none.
  final TowerStormAhead? storm;

  /// What it gives ([TowerSkyPair.good]) and takes ([TowerSkyPair.bad]);
  /// null under a clear sky.
  TowerSkyPair? get pair => towerSkyPairs[kind];
}

/// The skies ahead of [run] from the floor it stands on, the present one
/// first and the last one of the climb last (the Hooded Stranger's charm
/// counted in). Empty when the climb foretells none: no weather, rules
/// before 29, or a descent begun before rules 32.
List<TowerSkySpan> towerSkiesAhead(TowerRun run) {
  // (A descent keeps rules 16: its update, rules 32, is its own flag.)
  if (!run.weather ||
      (run.rules < towerStretchWeatherRules && !run.descentUpdate)) {
    return const [];
  }
  // A descent foretells its own sky only on rules 32 (TowerRun.descentUpdate):
  // one already under way keeps its old tags. Its last depth is the 24th.
  if (run.isDescent && !run.descentUpdate) return const [];
  final top = run.isDescent ? descentDepths : towerTop;
  final spans = <TowerSkySpan>[];
  var from = run.floor;
  while (from <= top) {
    final kind = towerRunWeatherAt(run, from)!.sky.kind;
    TowerStormAhead? storm;
    var at = from;
    while (at <= top) {
      final weather = towerRunWeatherAt(run, at)!;
      if (weather.sky.kind != kind) break;
      if (weather.stormCertain) {
        final plan = weather.anomaly!;
        storm = TowerStormAhead(
            floor: at,
            id: plan.anomaly.id,
            onset: plan.onset,
            last: plan.last,
            percent: plan.anomaly.tick!.percent);
      }
      at++;
    }
    spans
        .add(TowerSkySpan(kind: kind, from: from, until: at - 1, storm: storm));
    from = at;
  }
  return spans;
}
