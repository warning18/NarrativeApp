// À la carte Heat at the start (the December review, v2.10.45x): the Heat
// step's à la carte pick reaches the climb. It was dropped by
// TowerController._start, and the climb began at the highest open ladder
// Heat instead; "Climb again, same" passes the Heat the same way.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_heat_carte.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart'
    show towerIsCarte;
import 'package:narrative_data_app/screens/tower/tower_providers.dart';

import 'support/tower_data.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final data = towerDataFromAssets();

  Future<int> startAt(int heatWon, int asked) async {
    SharedPreferences.setMockInitialValues({
      towerMarksPrefsKey: jsonEncode(
        const TowerProgress().copyWith(wins: 1, heatWon: heatWon).toJson(),
      ),
    });
    final c = TowerController();
    for (var i = 0; i < 50 && c.state.value == null; i++) {
      await Future<void>.delayed(Duration.zero);
    }
    final run = await c.start(
      data: data,
      raceId: 'human',
      professionId: 'warrior',
      heat: asked,
    );
    c.dispose();
    return run.heat;
  }

  test("an open à la carte pick is the climb's Heat", () async {
    final carte = towerCarteHeatOf({
      TowerHeatRule.embers,
      TowerHeatRule.smoke,
    })!;
    expect(towerIsCarte(carte), isTrue);
    expect(await startAt(towerCarteOpenHeat + 1, carte), carte);
  });

  test('à la carte shut: the highest open ladder Heat, as before', () async {
    final carte = towerCarteHeatOf({
      TowerHeatRule.embers,
      TowerHeatRule.smoke,
    })!;
    final heat = await startAt(towerCarteOpenHeat - 1, carte);
    expect(towerIsCarte(heat), isFalse);
    expect(heat, const TowerProgress(heatWon: towerCarteOpenHeat - 1).heatOpen);
  });
}
