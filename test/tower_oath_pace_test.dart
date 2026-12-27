// The oath at its own pace (v2.10.447, the user's go on the clans study):
// on a climb begun with it, each gift counts double towards the oath, due at
// standing 4; the clans' skills, gifts and dice keep today's standing (0 to
// 6); the four heroes the story backs with three clans get a fourth. A climb
// saved before plays as it did.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_clans_open.dart';
import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();
  TowerRun start(int seed, {bool pace = true}) => towerStart(
        seed: seed,
        raceId: 'human',
        professionId: 'rogue',
        clanPool: towerStartClanPool,
        data: data,
        events: 0,
        rules: 1,
      ).copyWith(clanOathPace: pace);
  TowerReward gift(String clan) =>
      TowerReward(TowerRewardKind.skill, id: 'x', clan: clan);

  test('the switch is on; old saves load without it', () {
    expect(towerClanOathPaceOn, isTrue);
    final run = start(1);
    expect(run.toJson()['oathPace'], isTrue);
    final back = TowerRun.fromJson(
      jsonDecode(jsonEncode(run.toJson())) as Map<String, dynamic>,
    );
    expect(back.clanOathPace, isTrue);
    final old = Map<String, dynamic>.from(run.toJson())..remove('oathPace');
    expect(TowerRun.fromJson(old).clanOathPace, isFalse);
  });

  test('a gift counts double towards the oath, due at 4', () {
    final one = start(3).copyWith(floor: 3, taken: {1: gift('mire')});
    expect(towerStandingOf(one, data)['mire'], 2);
    expect(towerOathStandingOf(one, data)['mire'], 4);
    expect(towerOathStepOf(one), towerOathStepFast);
    expect(towerOathDue(one, data), ['mire']);
  });

  test('the skills keep today\'s standing, up to 6 (the dice at 5)', () {
    final run = start(3).copyWith(
      floor: 5,
      taken: {1: gift('mire'), 2: gift('mire'), 3: gift('mire')},
    );
    expect(towerStandingOf(run, data)['mire'], towerOathStep);
    expect(towerOathStandingOf(run, data)['mire'], towerOathStepFast);
  });

  test('a climb without it: the oath at 6, at today\'s pace', () {
    final one = start(
      3,
      pace: false,
    ).copyWith(floor: 3, taken: {1: gift('mire')});
    expect(towerOathStandingOf(one, data), towerStandingOf(one, data));
    expect(towerOathStepOf(one), towerOathStep);
    expect(towerOathDue(one, data), isEmpty);
  });

  test('the next floor won deals the oath due at 4', () {
    var run = start(11).copyWith(floor: 2, taken: {1: gift('mire')});
    run = towerAfterFight(run, data, won: true, healthLeft: run.health);
    expect(
      run.offer
          .where((r) => r.kind == TowerRewardKind.clanOath)
          .map((r) => r.id),
      contains('mire'),
    );
  });

  test('the fourth clans: four heroes, one each', () {
    expect(towerFourthClans, {
      'dwarf:warrior': 'crows',
      'elf:rogue': 'vigil',
      'human:cleric': 'crows',
      'human:mage': 'mire',
    });
    for (final MapEntry(:key, :value) in towerFourthClans.entries) {
      final [race, calling] = key.split(':');
      final before = towerClanPoolOf(race, calling, data, fourth: false);
      expect(before, hasLength(3), reason: key);
      expect(before, isNot(contains(value)), reason: key);
      expect(
          towerClanPoolOf(race, calling, data).toSet(),
          {
            ...before,
            value,
          },
          reason: key);
    }
  });

  test('the bot begins its climbs with it, as the app does', () {
    final run = playTowerRun(
      seed: 4,
      data: data,
      raceId: 'elf',
      professionId: 'rogue',
    );
    expect(run.clanOathPace, isTrue);
  });
}
