// The Tower's floor sky (lib/screens/tower/tower_sky.dart): the same for a
// run and a floor, a storm only where rain meets a Warden or Boss floor of
// the first band (a sandstorm of dust on floors 15 and 20), and embers by Heat.
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/data/climate.dart';
import 'package:narrative_data_app/screens/tower/tower_sky.dart';

void main() {
  test('a run and a floor always have the same sky', () {
    for (var floor = 1; floor <= 30; floor++) {
      final a = towerSkyOf(7, floor);
      final b = towerSkyOf(7, floor);
      expect(a.kind, b.kind);
      expect(a.storm, b.storm);
    }
  });

  test(
    'a storm is rain on floors 5 and 10, a sandstorm (dust) on 15 and 20',
    () {
      var storms = 0;
      for (var seed = 0; seed < 200; seed++) {
        for (var floor = 1; floor <= 30; floor++) {
          final sky = towerSkyOf(seed, floor);
          if (sky.storm) {
            storms++;
            expect(floor % 5, 0);
            expect(floor, lessThanOrEqualTo(20));
            expect(sky.kind, floor <= 10 ? WeatherKind.rain : WeatherKind.dust);
            expect(sky.sandstorm, floor > 10);
          }
        }
      }
      expect(storms, greaterThan(0));
    },
  );

  test('embers by Heat: none, 6, 14, 26', () {
    expect([0, 1, 2, 3].map(towerEmberCount), [0, 6, 14, 26]);
  });
}
