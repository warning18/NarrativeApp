// The Tower's seasons (UX-2): the calendar's four seasons, which skies take
// one, and that the layer shows only when it is on.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/climate.dart' show WeatherKind;
import 'package:narrative_data_app/screens/tower/ink/ink_seasons.dart';
import 'package:narrative_data_app/screens/tower/tower_sky.dart';

void main() {
  test('the climb passes spring, summer, autumn, winter in order', () {
    for (final f in [1, 5, 10]) {
      expect(seasonOfFloor(f), TowerSeason.spring, reason: 'floor $f');
    }
    for (final f in [11, 13, 15]) {
      expect(seasonOfFloor(f), TowerSeason.summer, reason: 'floor $f');
    }
    for (final f in [16, 18, 20]) {
      expect(seasonOfFloor(f), TowerSeason.autumn, reason: 'floor $f');
    }
    for (final f in [21, 25, 30]) {
      expect(seasonOfFloor(f), TowerSeason.winter, reason: 'floor $f');
    }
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

  test('the seasons are on', () => expect(towerSeasonsLive, isTrue));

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
