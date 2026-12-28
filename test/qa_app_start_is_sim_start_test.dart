// QA guard: a game begun by the app is the game the simulator measures.
// From 2.10.470 to 2.10.539 the app began a Green Descent without calling
// descentStart: a player's descent had none of the rules set there (its
// callings' cores, the Empty Face, its foes' scales, its own sky, the stun
// rule, the deep Treasure...), while the simulator, and every test, had them.
//
// The app's run is begun as the start screen begins it (TowerController.start),
// saved, and read back by a new app; the simulator's is the one the bot plays.
// Compared field by field as saved, but for what playing a floor changes and
// the few differences named below: a new field is compared by itself.
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_heat_carte.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/screens/tower/tower_providers.dart';

import 'support/tower_data.dart';

/// What the first fight and its table change (the bot's run is read there,
/// the earliest it shows it).
const _played = {
  'floor', 'health', 'status', 'taken', 'refused', 'offer', 'picks', //
  'spoils', 'potions', 'antidotes', 'die', 'seen', 'crest', 'last', 'coins',
  'coinsEarned', 'xp', 'levelUps', 'loot', 'table', 'gamble', 'gambles',
  'gambleOutcomes', 'pendingGear', 'pouch', 'tableKey', 'tableRerolls',
  'slain', 'killer', 'held', 'skillPlaced', 'dieKeeps', 'path', 'metIds',
  'descentStops', 'fighting', 'bargainDeals',
};

/// The differences meant: key, why.
const _meant = <String, String>{};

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

  Future<Map<String, dynamic>> byTheApp(TowerProgress progress,
      {required String calling,
      required bool descent,
      required int heat,
      Set<TowerHeatRule>? carte}) async {
    SharedPreferences.setMockInitialValues({
      towerMarksPrefsKey: jsonEncode(progress.toJson()),
    });
    final app = await openApp();
    await app.read(towerProvider.notifier).start(
        data: data,
        seed: 7,
        raceId: 'human',
        professionId: calling,
        heat: heat,
        carte: carte,
        descent: descent);
    app.dispose();
    final again = await openApp();
    final run = again.read(towerProvider).value!.run!.toJson();
    again.dispose();
    return run;
  }

  Map<String, dynamic> byTheBot(TowerProgress progress,
      {required String calling, required bool descent, required int heat}) {
    Map<String, dynamic>? begun;
    playTowerRun(
        seed: 7,
        data: data,
        progress: progress,
        raceId: 'human',
        professionId: calling,
        heat: heat,
        descent: descent,
        onTable: (run, _) => begun ??= run.toJson());
    return begun!;
  }

  // As the app reads its record (the clans' and callings' refunds paid).
  final fresh =
      const TowerProgress().withClansRefunded().withCallingsRefunded();
  final veteran = towerAllUnlocked
      .copyWith(
        heatWon: 3,
        towerHeatWon: 3,
        descentHeatWon: 3,
        bestFloor: 30,
        wins: 4,
        runs: 20,
        firstWinSettled: true,
        mastery: {
          for (final c in ['warrior', 'mage', 'rogue', 'cleric', 'ranger'])
            c: 60
        },
        favour: const {'dominion': 40, 'vigil': 12},
        kills: const {'goblin': 9},
      )
      .withClansRefunded()
      .withCallingsRefunded();

  for (final descent in [false, true]) {
    final mode = descent ? 'descent' : 'climb';
    for (final (who, progress, heat) in [
      ('a new player\'s', fresh, 0),
      ('a veteran\'s', veteran, 0),
      ('a veteran\'s Heat 2', veteran, 2),
    ]) {
      test('$who $mode is the simulator\'s', () async {
        final wrong = <String>{};
        for (final calling in [
          'warrior',
          'mage',
          'rogue',
          'cleric',
          'ranger'
        ]) {
          final app = await byTheApp(progress,
              calling: calling, descent: descent, heat: heat);
          final bot = byTheBot(progress,
              calling: calling, descent: descent, heat: heat);
          for (final key in {...app.keys, ...bot.keys}) {
            if (_played.contains(key) || _meant.containsKey(key)) continue;
            final a = jsonEncode(app[key]), b = jsonEncode(bot[key]);
            if (a != b) wrong.add('$key ($calling): app $a, simulator $b');
          }
        }
        expect(wrong, isEmpty);
      });
    }
  }

  test('a Heat à la carte is the simulator\'s, asked either way', () async {
    final wrong = <String>{};
    for (final descent in [false, true]) {
      for (final picks in [
        {TowerHeatRule.embers, TowerHeatRule.flame},
        {TowerHeatRule.smoke, TowerHeatRule.pyre, TowerHeatRule.ash},
      ]) {
        final heat = towerCarteHeatOf(picks)!;
        final bot =
            byTheBot(veteran, calling: 'mage', descent: descent, heat: heat);
        // The Heat step answers the number; the picks may be passed as such.
        for (final (how, app) in [
          (
            'its number',
            await byTheApp(veteran,
                calling: 'mage', descent: descent, heat: heat)
          ),
          (
            'its picks',
            await byTheApp(veteran,
                calling: 'mage', descent: descent, heat: 0, carte: picks)
          ),
        ]) {
          expect(app['heat'], heat, reason: '$picks by $how');
          for (final key in {...app.keys, ...bot.keys}) {
            if (_played.contains(key) || _meant.containsKey(key)) continue;
            final a = jsonEncode(app[key]), b = jsonEncode(bot[key]);
            if (a != b) {
              wrong.add('$key ($picks by $how, descent $descent): '
                  'app $a, simulator $b');
            }
          }
        }
      }
    }
    expect(wrong, isEmpty);
  });
}
