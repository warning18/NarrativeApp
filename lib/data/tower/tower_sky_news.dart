// The Tower's weather as the player can foresee it (rules 28): the sky of the
// floor, the last floor it holds, what comes next, and what each gives and
// takes. For the route, the floor's sheet and the fire. Read-only.
import '../climate.dart' show WeatherKind;
import '../weather_effects.dart' show TowerSkyPair, towerSkyPairs;
import 'tower_run.dart';
import 'tower_stranger.dart' show towerRunSkyOf;
import 'tower_tables.dart' show towerTop;
import 'tower_weather.dart' show towerStretchWeatherRules;

/// One sky over the climb's floors [from] to [until].
class TowerSkySpan {
  const TowerSkySpan(
      {required this.kind,
      required this.from,
      required this.until,
      required this.stormFloors});

  /// The sky; WeatherKind.clear, nothing to say.
  final WeatherKind kind;
  final int from;
  final int until;

  /// The guardians' floors among them where it is a certain storm.
  final List<int> stormFloors;

  /// What it gives ([TowerSkyPair.good]) and takes ([TowerSkyPair.bad]);
  /// null under a clear sky.
  TowerSkyPair? get pair => towerSkyPairs[kind];
}

/// The skies ahead of [run] from the floor it stands on, the present one
/// first and the last one of the climb last (the Hooded Stranger's charm
/// counted in). Empty when the climb foretells none: no weather, or rules
/// before 28.
List<TowerSkySpan> towerSkiesAhead(TowerRun run) {
  if (!run.weather || run.rules < towerStretchWeatherRules) return const [];
  final spans = <TowerSkySpan>[];
  var from = run.floor;
  while (from <= towerTop) {
    final kind = towerRunSkyOf(run, from).kind;
    final storms = <int>[];
    var at = from;
    while (at <= towerTop) {
      final sky = towerRunSkyOf(run, at);
      if (sky.kind != kind) break;
      if (sky.storm) storms.add(at);
      at++;
    }
    spans.add(TowerSkySpan(
        kind: kind, from: from, until: at - 1, stormFloors: storms));
    from = at;
  }
  return spans;
}
