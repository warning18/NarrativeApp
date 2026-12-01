// The Tower's seasons (UX-2): the calendar's four seasons, which skies take
// one, and that the layer shows only when it is on.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/climate.dart' show WeatherKind;
import 'package:narrative_data_app/screens/tower/ink/ink_seasons.dart';
import 'package:narrative_data_app/screens/tower/tower_sky.dart';

void main() {
  test('the calendar gives the northern seasons', () {
    expect(seasonOfMonth(12), TowerSeason.winter);
    expect(seasonOfMonth(2), TowerSeason.winter);
    expect(seasonOfMonth(3), TowerSeason.spring);
    expect(seasonOfMonth(7), TowerSeason.summer);
    expect(seasonOfMonth(11), TowerSeason.autumn);
    expect(seasonNow(DateTime(2026, 10, 3)), TowerSeason.autumn);
  });

  test('a storm, ash or snow floor takes no season', () {
    expect(towerSeasonFits(const TowerSky(WeatherKind.clear)), isTrue);
    expect(towerSeasonFits(const TowerSky(WeatherKind.fog)), isTrue);
    expect(towerSeasonFits(const TowerSky(WeatherKind.rain)), isTrue);
    expect(towerSeasonFits(const TowerSky(WeatherKind.rain, storm: true)),
        isFalse);
    expect(towerSeasonFits(const TowerSky(WeatherKind.ash)), isFalse);
    expect(towerSeasonFits(const TowerSky(WeatherKind.snow)), isFalse);
  });

  test('the layer is off by default', () => expect(towerSeasonsLive, isFalse));

  testWidgets('the layer paints and stops under reduce motion', (t) async {
    await t.pumpWidget(
        const MaterialApp(home: InkSeasonLayer(season: TowerSeason.winter)));
    await t.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const Key('tower_season_winter')), findsOneWidget);
    await t.pumpWidget(const MediaQuery(
        data: MediaQueryData(disableAnimations: true),
        child: MaterialApp(home: InkSeasonLayer(season: TowerSeason.winter))));
    await t.pump();
    expect(find.byKey(const Key('tower_season_winter')), findsNothing);
  });
}
