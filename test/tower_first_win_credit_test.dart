// The first win pays its 30 marks at whatever Heat (#1842): a record that
// proves they were never paid is credited, once, as it is read.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_coins.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';

void main() {
  int owed(Map<String, dynamic> json) =>
      TowerProgress.fromJson(json).firstWinOwed;

  test('credited where every win is known to be at a Heat', () {
    expect(owed({'wins': 1, 'heatWon': 1}), towerFirstWinMarks);
    expect(owed({'wins': 2, 'heatWon': 2}), towerFirstWinMarks);
    expect(
        owed({'wins': 1, 'descentWins': 1, 'heatWon': 1, 'descentHeatWon': 1}),
        towerFirstWinMarks,
        reason: 'the Descent\'s');
    expect(
        owed({
          'wins': 2,
          'descentWins': 1,
          'heatWon': 2,
          'towerHeatWon': 1,
          'descentHeatWon': 2,
        }),
        2 * towerFirstWinMarks,
        reason: 'one win in each, both at a Heat');
  });

  test('left as it is where the 30 may have been paid', () {
    for (final json in [
      <String, dynamic>{},
      {'wins': 1, 'heatWon': 0},
      {'wins': 2, 'heatWon': 1}, // Heat 0 then 1, or 1 twice.
      {'wins': 3, 'heatWon': 2},
    ]) {
      final p = TowerProgress.fromJson(json);
      expect(p.firstWinOwed, 0, reason: '$json');
      expect(identical(p.withFirstWinCredited(), p), isTrue);
    }
    // One win in each mode on a save whose Heat record was shared: the
    // Descent's is known, the Tower's may have been the plain climb.
    expect(
        owed({
          'wins': 2,
          'descentWins': 1,
          'heatWon': 1,
          'descentHeatWon': 1,
        }),
        towerFirstWinMarks);
  });

  test('paid once, saved, and never on top of the new rule', () async {
    SharedPreferences.setMockInitialValues({
      towerMarksPrefsKey: jsonEncode({
        'marks': 7,
        'wins': 1,
        'heatWon': 1,
        'clansRefunded': true,
        'callingsRefunded': true,
      }),
    });
    expect((await TowerSave.open()).loadProgress().marks, 7 + 30);
    await Future<void>.delayed(Duration.zero);
    expect((await TowerSave.open()).loadProgress().marks, 7 + 30);

    // A first win at Embers under the new rule: 30 and 20, nothing more.
    SharedPreferences.setMockInitialValues({});
    const won = TowerRun(
        seed: 1,
        raceId: 'human',
        professionId: 'warrior',
        health: 1,
        status: TowerStatus.won,
        heat: 1);
    final banked = await (await TowerSave.open()).endRun(won);
    expect(banked.marks, won.marks + 50);
    expect((await TowerSave.open()).loadProgress().marks, banked.marks);
  });
}
