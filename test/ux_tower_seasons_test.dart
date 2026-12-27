// The Tower's seasons (UX-2): the calendar's four seasons, which skies take
// one, and that the layer shows only when it is on.
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
    expect(
      towerSeasonFits(const TowerSky(WeatherKind.rain, storm: true)),
      isFalse,
    );
    expect(towerSeasonFits(const TowerSky(WeatherKind.ash)), isFalse);
    expect(towerSeasonFits(const TowerSky(WeatherKind.snow)), isFalse);
  });

  test('the seasons are on', () => expect(towerSeasonsLive, isTrue));

  testWidgets('the layer paints and stops under reduce motion', (t) async {
    await t.pumpWidget(
      const MaterialApp(home: InkSeasonLayer(season: TowerSeason.winter)),
    );
    await t.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const Key('tower_season_winter')), findsOneWidget);
    await t.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(disableAnimations: true),
        child: MaterialApp(home: InkSeasonLayer(season: TowerSeason.winter)),
      ),
    );
    await t.pump();
    expect(find.byKey(const Key('tower_season_winter')), findsNothing);
  });

  // A door climb crosses a season's floors: the painter must not trust a
  // picture map that holds another season's sprites (it threw "Null check
  // operator used on a null value" on `images[name]!`).
  testWidgets(
      'a painter given another season\'s pictures paints nothing, '
      'and does not throw', (t) async {
    rootBundle.clear();
    final autumn = <String, ui.Image>{};
    await t.runAsync(() async {
      for (final n in const [
        'leaf1',
        'leaf2',
        'leaf3',
        'a_ginkgo',
        'a_elm',
        'a_aspen',
        'a_curled',
        'a_willow',
      ]) {
        autumn[n] = await InkSeasonSprites.load(n);
      }
    });
    expect(autumn, isNotEmpty);
    for (final season in [TowerSeason.spring, TowerSeason.summer]) {
      final painter = InkSeasonPainter(season, ValueNotifier(3.0), autumn);
      final recorder = ui.PictureRecorder();
      painter.paint(ui.Canvas(recorder), const Size(360, 700));
      recorder.endRecording();
    }
    // An empty map too.
    InkSeasonPainter(
      TowerSeason.autumn,
      ValueNotifier(3.0),
      const {},
    ).paint(ui.Canvas(ui.PictureRecorder()), const Size(360, 700));
  });

  testWidgets('the season changes while the other season\'s pictures load', (
    t,
  ) async {
    rootBundle.clear();
    final season = ValueNotifier(TowerSeason.autumn);
    await t.pumpWidget(
      MaterialApp(
        home: ValueListenableBuilder<TowerSeason>(
          valueListenable: season,
          builder: (_, s, __) => InkSeasonLayer(season: s),
        ),
      ),
    );
    season.value = TowerSeason.spring; // before the autumn load ends
    await t.pump();
    for (var i = 0; i < 6; i++) {
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await t.pump(const Duration(milliseconds: 100));
    }
    expect(find.byKey(const Key('tower_season_spring')), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
