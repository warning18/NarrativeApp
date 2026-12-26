// Floor 21 as a slope (v2.10.430, tower_upper_slope.dart): the upper foes'
// extra health over floors 21 to 24, a quarter a floor.
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_upper_slope.dart';

import 'support/tower_data.dart';

void main() {
  test('the extra health comes in a quarter a floor from 21 to 24', () {
    double health(int floor) =>
        1.08 * towerUpperSlopeOf(on: true, floor: floor, topScale: 1.08);
    expect(towerUpperSlopeOf(on: true, floor: 20, topScale: 1.0), 1.0);
    expect(health(21), closeTo(1.02, 1e-9));
    expect(health(22), closeTo(1.04, 1e-9));
    expect(health(23), closeTo(1.06, 1e-9));
    expect(health(24), closeTo(1.08, 1e-9));
    expect(health(29), closeTo(1.08, 1e-9));
    expect(towerUpperSlopeOf(on: false, floor: 21, topScale: 1.08), 1.0);
  });

  test('the climb keeps it in its save; an old save plays as before', () {
    final run = towerStart(
            seed: 7,
            raceId: 'human',
            professionId: 'warrior',
            clanId: '',
            data: towerDataFromAssets())
        .copyWith(upperSlope: true);
    expect(TowerRun.fromJson(run.toJson()).upperSlope, isTrue);
    final old = run.toJson()..remove('upperSlope');
    expect(TowerRun.fromJson(old).upperSlope, isFalse);
  });

  test('the bot starts a new climb on it', () {
    final run = playTowerRun(seed: 3, data: towerDataFromAssets());
    expect(run.upperSlope, isTrue);
  });
}
