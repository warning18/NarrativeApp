// QA guard (L3 item 5, docs/qa/l3-2.10.101.md): a climb saved at any step it
// asks a choice at, and read back, goes on exactly as the run that was never
// saved, on every rules the app can still load (1 to 13: an old save keeps
// the rules it began on). Every pick the bot is offered (the pouch's cards,
// the rule and fuse cards, the loot, the level up, the clans' offers) is made
// on the run and on its copy read back from JSON: the two runs that come out
// are the same, byte for byte. An old save, written before a field existed,
// is a run without that field: the same run, with every key still at its
// default left out of the JSON, reads back the same.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_doors.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_rare_cards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/data/tower/tower_weather.dart';

import 'support/tower_data.dart';
import 'support/tower_sweep.dart';

TowerRun _back(TowerRun run) =>
    TowerRun.fromJson(jsonDecode(jsonEncode(run.toJson())));

void main() {
  final data = towerDataFromAssets();
  setUp(() {
    towerDoorsOverride = true;
    towerWeatherOverride = true;
  });
  tearDown(() {
    towerDoorsOverride = null;
    towerWeatherOverride = null;
  });

  test('a save read back goes on the same at every pick, on rules 1 to 13', () {
    var picks = 0, withPouch = 0, withRare = 0;
    final seenRules = <int>{};
    for (var rules = 1; rules <= towerRulesMax; rules++) {
      for (var seed = 1; seed <= 10; seed++) {
        for (final heat in [0, 3]) {
          playTowerRun(
            seed: seed * 17 + rules,
            data: data,
            progress: towerAllUnlocked,
            professionId: [
              'warrior',
              'mage',
              'cleric',
              'rogue',
              'ranger',
            ][seed % 5],
            rules: rules,
            heat: heat,
            choice: (run) {
              final hero = towerHeroOf(run, data);
              final idx = sweepBotIndex(run, hero, data);
              final back = _back(run);
              final a = towerPick(run, data, idx, hero: hero);
              final b = towerPick(
                back,
                data,
                idx,
                hero: towerHeroOf(back, data),
              );
              expect(
                jsonEncode(b.toJson()),
                jsonEncode(a.toJson()),
                reason:
                    'rules $rules seed ${seed * 17 + rules} Heat $heat '
                    'floor ${run.floor}: the pick differs after a save',
              );
              picks++;
              seenRules.add(rules);
              if (run.pouches) withPouch++;
              if (run.offer.any(towerIsRareCard)) withRare++;
              return idx;
            },
          );
        }
      }
    }
    expect(seenRules.length, towerRulesMax, reason: 'a rules never played');
    expect(picks, greaterThan(2000));
    expect(withPouch, greaterThan(0));
    expect(withRare, greaterThan(0));
  }, timeout: const Timeout(Duration(minutes: 5)));

  // An old save lacks the fields the later rules added: each key of a run's
  // JSON, left out on its own, still reads back (floor, health, status and the run's
  // identity are not optional: a save without them is not a save).
  const required = {'seed', 'race', 'profession', 'floor', 'health', 'status'};
  test('a save lacking any one optional field still reads back', () {
    var checked = 0;
    final threw = <String>{};
    for (var rules = 1; rules <= towerRulesMax; rules++) {
      for (var seed = 1; seed <= 4; seed++) {
        playTowerRun(
          seed: seed * 31 + rules,
          data: data,
          progress: towerAllUnlocked,
          rules: rules,
          heat: seed % 4,
          choice: (run) {
            final json = run.toJson();
            for (final key in json.keys.where((k) => !required.contains(k))) {
              final cut = jsonDecode(jsonEncode(json)) as Map<String, dynamic>
                ..remove(key);
              try {
                final old = TowerRun.fromJson(cut);
                expect(old.floor, run.floor, reason: 'without $key');
                expect(old.status, run.status, reason: 'without $key');
                expect(old.health, run.health, reason: 'without $key');
                // And it can be saved again and read once more.
                TowerRun.fromJson(
                  jsonDecode(jsonEncode(old.toJson())) as Map<String, dynamic>,
                );
              } catch (e) {
                if (e is TestFailure) rethrow;
                threw.add(key);
              }
              checked++;
            }
            return null;
          },
        );
      }
    }
    expect(
      threw,
      isEmpty,
      reason: 'a save lacking one of these fields cannot be read: $threw',
    );
    expect(checked, greaterThan(2000));
  }, timeout: const Timeout(Duration(minutes: 5)));
}
