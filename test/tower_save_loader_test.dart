// The Tower's save loader (docs/proposals/tower-round-core.md, item 3): an
// unknown name or a missing field takes its default; a save that still
// can't be read is kept aside, its marks banked when they can be read, the
// run cleared and the error reported; a good save reads back as it was.
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_events.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';

import 'support/tower_data.dart';
import 'support/tower_old_rules.dart';

void main() {
  // Written with the rules of v2.10.200 off (test/support/tower_old_rules.dart).
  towerPinRulesOff();
  final data = towerDataFromAssets();

  /// A climb of [rules] on the live events, saved at each fight and event
  /// and at its end.
  List<TowerRun> climbOf(int rules, int seed, {int heat = 0}) {
    final saved = <TowerRun>[];
    final end = playTowerRun(
      seed: seed,
      data: data,
      progress: seed.isEven ? towerAllUnlocked : const TowerProgress(),
      events: towerEventsLive,
      heat: heat,
      rules: rules,
      onFight: (run, _) => saved.add(run),
      onEvent: (run, _) => saved.add(run),
    );
    return [...saved, end];
  }

  Map<String, dynamic> saveOf(TowerRun run) =>
      jsonDecode(jsonEncode(run.toJson())) as Map<String, dynamic>;

  final sample = climbOf(towerRulesLive, 3)[4];

  group('tolerant reads', () {
    test('an unknown status reads as climbing', () {
      final run = TowerRun.fromJson({...saveOf(sample), 'status': 'flying'});
      expect(run.status, TowerStatus.climbing);
      expect(run.seed, sample.seed);
      expect(run.floor, sample.floor);
    });

    test('an unknown table reads as none', () {
      final run = TowerRun.fromJson({...saveOf(sample), 'table': 'altar'});
      expect(run.table, isNull);
    });

    test('a card of an unknown kind is dropped, the rest kept', () {
      final json = saveOf(sample);
      final taken = {
        ...(json['taken'] as Map? ?? const {}),
        '29': {'kind': 'relic', 'id': 'x'},
      };
      final run = TowerRun.fromJson({
        ...json,
        'taken': taken,
        'offer': [
          {'kind': 'relic', 'id': 'x'},
          {'kind': 'purse', 'amount': 3},
        ],
        'stallOffer': [
          {'kind': 'relic'},
        ],
        'loot': {
          '28': {'kind': 'relic'},
        },
        'levelUps': {
          '28': [
            {'kind': 'relic'},
            null,
          ],
        },
        'gambles': {
          '28': [
            {'kind': 'relic'},
          ],
        },
        'startGear': {'kind': 'relic'},
      });
      expect(run.taken.containsKey(29), isFalse);
      expect(run.taken.length, sample.taken.length);
      expect(run.offer.map((c) => c.kind), [TowerRewardKind.purse]);
      expect(run.stallOffer, isEmpty);
      expect(run.loot.containsKey(28), isFalse);
      expect(run.levelUps[28], [null, null]);
      expect(run.gambles[28], isEmpty);
      expect(run.startGear, isNull);
    });

    test(
      'an event result of an unknown kind, or without its floors, is none',
      () {
        expect(
          TowerRun.fromJson({
            ...saveOf(sample),
            'last': {'kind': 'earthquake', 'passed': true, 'from': 3, 'to': 4},
          }).lastEvent,
          isNull,
        );
        expect(
          TowerRun.fromJson({
            ...saveOf(sample),
            'last': {'kind': 'test', 'passed': true},
          }).lastEvent,
          isNull,
        );
        expect(
          TowerEventResult.tryFromJson({
            'kind': 'test',
            'passed': true,
            'from': 3,
            'to': 3,
          })?.kind,
          TowerEventKind.test,
        );
      },
    );

    test('a floor key that is not a number is skipped', () {
      final run = TowerRun.fromJson({
        ...saveOf(sample),
        'xp': {'1': 4, 'two': 5},
        'rerolls': {'x': 1},
      });
      expect(run.xp, {1: 4});
      expect(run.rerolls, isEmpty);
    });

    test('missing fields load with their defaults', () {
      final run = TowerRun.fromJson({
        'seed': 5,
        'race': 'human',
        'profession': 'warrior',
        'picks': <int>[],
      });
      expect(run.status, TowerStatus.climbing);
      expect(run.floor, 1);
      expect(run.health, 0);
      expect(run.coins, 0);
      expect(run.heat, 0);
      expect(run.rules, 1);
      expect(run.table, isNull);
      expect(run.offer, isEmpty);
      expect(run.lastEvent, isNull);
      expect(TowerProgress.fromJson(const {}).marks, 0);
    });

    test('the enum helpers', () {
      expect(
        towerEnumOr(TowerStatus.values, 'won', TowerStatus.dead),
        TowerStatus.won,
      );
      expect(
        towerEnumOr(TowerStatus.values, null, TowerStatus.dead),
        TowerStatus.dead,
      );
      expect(towerEnumOrNull(TowerTableKind.values, 7), isNull);
    });
  });

  group('a save that cannot be read', () {
    late List<FlutterErrorDetails> reported;
    late FlutterExceptionHandler? before;

    setUp(() {
      reported = [];
      before = FlutterError.onError;
      FlutterError.onError = reported.add;
    });
    tearDown(() => FlutterError.onError = before);

    Future<TowerSave> saveWith(String run, {TowerProgress? progress}) async {
      SharedPreferences.setMockInitialValues({
        towerRunPrefsKey: run,
        towerRunUnreadablePrefsKey: 'an older one',
        if (progress != null) towerMarksPrefsKey: jsonEncode(progress.toJson()),
      });
      return TowerSave.open();
    }

    test(
      'wrong types: kept aside, its marks banked, the run cleared',
      () async {
        const progress = TowerProgress(marks: 7, runs: 2, bestFloor: 4);
        final json = {
          ...saveOf(sample),
          'floor': 9,
          'crest': 0,
          'status': 'climbing',
          'spent': 1,
          'xp': 'not a map',
        };
        final raw = jsonEncode(json);
        final save = await saveWith(raw, progress: progress);
        expect(save.loadRun(), isNull);
        expect(reported, hasLength(1));
        expect(save.prefs.getString(towerRunUnreadablePrefsKey), raw);
        expect(save.prefs.getString(towerRunPrefsKey), isNull);
        final marks =
            towerMarksOf(
              8,
              sample.refused.length,
              heat: sample.heat,
              rules: sample.rules,
            ) -
            1;
        final after = save.loadProgress();
        expect(after.marks, progress.marks + marks);
        expect(after.runs, 3);
        expect(after.bestFloor, 9);
        expect(after.wins, 0);
        // Read again, a fresh session finds no run and the same record.
        final again = TowerSave(save.prefs);
        expect(again.loadRun(), isNull);
        expect(again.loadProgress().toJson(), after.toJson());
        expect(reported, hasLength(1));
      },
    );

    test('no seed: unreadable, its marks still banked', () async {
      final json = saveOf(sample)..remove('seed');
      final save = await saveWith(jsonEncode(json));
      expect(save.loadRun(), isNull);
      expect(reported, hasLength(1));
      expect(save.loadProgress().runs, 1);
      expect(save.loadProgress().marks, greaterThanOrEqualTo(0));
    });

    test('not JSON: kept aside, no marks banked, progress intact', () async {
      const progress = TowerProgress(marks: 12, runs: 5, wins: 1, heatWon: 0);
      const raw = '{"seed": 4, "floor": 1';
      final save = await saveWith(raw, progress: progress);
      expect(save.loadRun(), isNull);
      expect(reported, hasLength(1));
      expect(save.prefs.getString(towerRunUnreadablePrefsKey), raw);
      expect(save.prefs.getString(towerRunPrefsKey), isNull);
      expect(save.loadProgress().toJson(), progress.toJson());
    });

    test('JSON with no floor: no marks banked', () async {
      const progress = TowerProgress(marks: 3);
      final save = await saveWith('[1, 2]', progress: progress);
      expect(save.loadRun(), isNull);
      expect(reported, hasLength(1));
      expect(save.loadProgress().toJson(), progress.toJson());
    });

    test('an unreadable marks save is kept aside and reported', () async {
      SharedPreferences.setMockInitialValues({towerMarksPrefsKey: '{oops'});
      final save = await TowerSave.open();
      expect(save.loadProgress().marks, 0);
      expect(reported, hasLength(1));
      expect(save.prefs.getString(towerMarksUnreadablePrefsKey), '{oops');
    });

    test('a good save loads, nothing reported or kept aside', () async {
      SharedPreferences.setMockInitialValues({});
      final save = await TowerSave.open();
      await save.saveRun(sample);
      expect(jsonEncode(save.loadRun()!.toJson()), jsonEncode(sample.toJson()));
      expect(reported, isEmpty);
      expect(save.prefs.getString(towerRunUnreadablePrefsKey), isNull);
    });
  });

  test('a good save reads back byte for byte, rules 1 to 7', () {
    var checked = 0;
    for (var rules = 1; rules <= towerRulesMax; rules++) {
      for (final seed in [1, 2]) {
        for (final run in climbOf(rules, seed, heat: rules >= 6 ? 3 : 0)) {
          final raw = jsonEncode(run.toJson());
          final back = TowerRun.fromJson(jsonDecode(raw));
          expect(
            jsonEncode(back.toJson()),
            raw,
            reason: 'rules $rules, seed $seed, floor ${run.floor}',
          );
          checked++;
        }
      }
    }
    expect(checked, greaterThan(14));
  });
}
