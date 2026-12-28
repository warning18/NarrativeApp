// QA guards for the encounter memory (rules 36, 2.10.540), through the app's
// own start, save and end: the weights stay within 0.8 to 3.5 whatever a
// player has met; a game closed and opened again draws what it drew; a game
// counts once, even when the app is closed on its last blow, before the end
// screen has banked it; and a descent never moves the Tower's counts.
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/screens/tower/tower_providers.dart';

import 'support/memory_draws.dart';
import 'support/tower_data.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final data = towerDataFromAssets();

  Future<ProviderContainer> openApp() async {
    final app = ProviderContainer();
    app.listen(towerProvider, (_, __) {});
    while (app.read(towerProvider).value == null) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
    return app;
  }

  /// A player's record after [games] played in a row, climbs and descents.
  TowerProgress played(int games, {int from = 1}) {
    var progress = towerAllUnlocked;
    for (var g = 0; g < games; g++) {
      progress = progress.afterRun(playTowerRun(
          seed: from + g, data: data, progress: progress, descent: g.isOdd));
    }
    return progress;
  }

  Map<String, String> drawsOf(TowerRun run) =>
      run.isDescent ? descentDrawsOf(run) : towerDrawsOf(run);

  test('the weights: 0.8 to 3.5, whatever was met', () {
    final seen = <double>{};
    for (var player = 0; player < 4; player++) {
      final progress = played(40, from: 1 + player * 40);
      for (final descent in [false, true]) {
        seen.addAll(progress.memoryWeightsFor(descent: descent).values);
      }
    }
    // And a player who never met one, for years.
    const wild = TowerProgress(memorySince: {
      'tower.relics': 100000,
      'descent.dev:bridge': 100000,
    }, memoryMet: {
      'tower.trader'
    });
    for (final descent in [false, true]) {
      seen.addAll(wild.memoryWeightsFor(descent: descent).values);
    }
    expect(seen.where((w) => w < .8 || w > 3.5), isEmpty);
    expect(seen, containsAll([.8, 3.5]));
  });

  for (final descent in [false, true]) {
    final mode = descent ? 'descent' : 'climb';

    test('a $mode closed and opened again draws the same', () async {
      final before = played(12);
      expect(before.memoryWeightsFor(descent: descent), isNotEmpty);
      SharedPreferences.setMockInitialValues(
          {towerMarksPrefsKey: jsonEncode(before.toJson())});
      var app = await openApp();
      final begun = await app.read(towerProvider.notifier).start(
          data: data,
          seed: 540,
          raceId: 'human',
          professionId: 'mage',
          descent: descent);
      expect(begun.memory, before.memoryWeightsFor(descent: descent));
      app.dispose();
      // The record moves on meanwhile (another device's save, a repair): the
      // game under way keeps what it froze.
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
          towerMarksPrefsKey, jsonEncode(played(20, from: 900).toJson()));
      app = await openApp();
      final again = app.read(towerProvider).value!.run!;
      expect(again.memory, begun.memory);
      expect(drawsOf(again), drawsOf(begun));
      app.dispose();
    });

    test('a $mode counts once, the app closed on its last blow', () async {
      final before = played(6);
      final ended = playTowerRun(
          seed: 41, data: data, progress: before, descent: descent);
      expect(ended.isOver && ended.seen.isNotEmpty, isTrue);
      final once = before.afterRun(ended);
      SharedPreferences.setMockInitialValues(
          {towerMarksPrefsKey: jsonEncode(before.toJson())});
      // The fight's end saved, the end screen never reached.
      await (await TowerSave.open()).saveFightResult(ended);
      for (var opening = 1; opening <= 3; opening++) {
        final app = await openApp();
        final now = (await TowerSave.open()).loadProgress();
        expect(now.memorySince, once.memorySince, reason: 'opening $opening');
        expect(now.memoryMet, once.memoryMet, reason: 'opening $opening');
        expect(now.runs, before.runs + 1, reason: 'opening $opening');
        app.dispose();
      }
      // The other mode's counts are untouched.
      final other = descent ? 'tower.' : 'descent.';
      Map<String, int> of(TowerProgress p) => {
            for (final e in p.memorySince.entries)
              if (e.key.startsWith(other)) e.key: e.value
          };
      expect(of(once), of(before));
    });
  }
}
