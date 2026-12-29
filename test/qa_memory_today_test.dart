// QA guards for the encounter memory (rules 36, 2.10.540, the user's yes),
// written on 2.10.539 before it was built: the numbers below are 539's.
// - A new player, or one with no memory, draws exactly what 539 draws, seed
//   by seed: events, stores, who keeps them, the doors, the Descent's events.
// - A climb, a descent and a record saved on 539 load, and keep 539's draws.
// - In a Descent the picture at a stall is the merchant whose wares are shown
//   (539 showed the trader's or the hooded one's at a rare merchant's stall).
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/descent_stops.dart';
import 'package:narrative_data_app/data/tower/tower_descent.dart';
import 'package:narrative_data_app/data/tower/tower_events.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_rare_merchants.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_stranger.dart';
import 'package:narrative_data_app/screens/tower/tower_merchant_keeper.dart'
    show towerMerchantKeeperOf;

import 'support/memory_draws.dart';
import 'support/tower_data.dart';

const _seeds = 1000;

void main() {
  final data = towerDataFromAssets();
  final saved = jsonDecode(
          File('test/fixtures/tower_saves_2_10_539.json').readAsStringSync())
      as Map<String, dynamic>;

  /// What [seeds] games draw, by kind of place: how many, and a digest.
  Map<String, String> pinned(Map<String, String> Function(int seed) drawsOf,
      {Set<String> but = const {}}) {
    final by = <String, List<String>>{};
    for (var seed = 1; seed <= _seeds; seed++) {
      for (final MapEntry(:key, :value) in drawsOf(seed).entries) {
        final kind = key.split(':').first;
        if (!but.contains(kind)) {
          (by[kind] ??= []).add('$seed $key $value');
        }
      }
    }
    return {
      for (final MapEntry(:key, :value) in by.entries)
        key: '${value.length} ${digestOf(value)}',
    };
  }

  test('no memory: a new climb draws what 539 drew, seed by seed', () {
    expect(
        pinned((seed) => towerDrawsOf(towerStart(
            seed: seed, raceId: 'human', professionId: 'warrior', data: data))),
        const {
          'event': '10147 2e3011ba',
          'store': '3968 9427d538',
          'keeper': '998 3e561c6f',
          'doors': '6000 48b4d79d',
        });
  });

  test('no memory: a new descent draws the events 539 drew', () {
    // Its keepers apart: 539 showed the wrong ones (below).
    expect(
        pinned(
            (seed) => descentDrawsOf(descentStart(
                seed: seed,
                raceId: 'human',
                professionId: 'warrior',
                data: data)),
            but: {'keeper'}),
        const {'event': '6868 77491eba'});
  });

  test('a climb and a descent saved on 539 load and keep their draws', () {
    for (final (mode, drawsOf) in [
      ('tower', towerDrawsOf),
      ('descent', descentDrawsOf),
    ]) {
      final old = saved[mode] as Map<String, dynamic>;
      for (final save in old['runs'] as List) {
        final run = TowerRun.fromJson((save as Map).cast<String, dynamic>());
        final draws = drawsOf(run);
        if (run.isDescent) draws.removeWhere((k, _) => k.startsWith('keeper'));
        expect(draws, save['qaDraws'], reason: '$mode seed ${run.seed}');
        // And as saved again by the new version, then read back.
        final again = TowerRun.fromJson(
            jsonDecode(jsonEncode(run.toJson())) as Map<String, dynamic>);
        expect(again.toJson(), run.toJson());
      }
    }
  });

  test('a record saved on 539 loads whole', () {
    final old = (saved['progress'] as Map).cast<String, dynamic>();
    final now = TowerProgress.fromJson(old).toJson();
    for (final MapEntry(:key, :value) in old.entries) {
      expect(now[key], value, reason: key);
    }
  });

  test('a Descent stall\'s picture is the merchant whose wares it shows', () {
    final wrong = <String>[];
    final seen = <TowerKeeper>{};
    for (var seed = 1; seed <= 3 * _seeds; seed++) {
      final run = descentStart(
          seed: seed, raceId: 'human', professionId: 'warrior', data: data);
      final depths = {
        for (final node in descentMapNodesOf(run))
          if (descentStopKindOf(node) == DescentStopKind.shop) node.depth,
      };
      for (final depth in depths) {
        final at = descentShopAt(run, depth);
        // Whose wares: a rare merchant's three, else the trader's (the Hooded
        // Stranger never comes down).
        final wares = switch (towerRareKeeperAt(at, depth)) {
          TowerRareKeeper.skills => TowerKeeper.skillSeller,
          TowerRareKeeper.dice => TowerKeeper.diceSeller,
          TowerRareKeeper.relics => TowerKeeper.relicSeller,
          null => TowerKeeper.bearded,
        };
        final shown = towerMerchantKeeperOf(at);
        seen.add(wares);
        if (shown != wares) {
          wrong.add('seed $seed depth $depth: ${wares.name}\'s wares, '
              '${shown.name}\'s picture');
        }
      }
    }
    expect(seen, {
      TowerKeeper.bearded,
      TowerKeeper.skillSeller,
      TowerKeeper.diceSeller,
      TowerKeeper.relicSeller,
    });
    expect(wrong, isEmpty);
  });
}
