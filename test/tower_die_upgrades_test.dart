// The Tower's face changes as Story's DieUpgrades (tower_die_upgrades.dart,
// the user's go of 5 December 2026): FaceUpgrade.shift, written by the
// Tower alone; a story save reads and re-saves byte for byte as before.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/dice_faces.dart'
    show isTowerEmptyFace;

import 'package:narrative_data_app/combat/face_smithing.dart';
import 'package:narrative_data_app/data/tower/tower_bargains.dart';
import 'package:narrative_data_app/data/tower/tower_coin_sink.dart';
import 'package:narrative_data_app/data/tower/tower_die_upgrades.dart';
import 'package:narrative_data_app/data/tower/tower_fresh.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_session.dart';
import 'package:narrative_data_app/providers/player_session_provider.dart';

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();
  TowerRun run() =>
      towerStart(seed: 3, raceId: 'human', professionId: 'warrior', data: data);

  test('a shift: last, on any face, never below 0, no Hammersmith mark', () {
    const faces = [
      {'type': 'Attack', 'value': 2, 'element': 'None'},
      {'type': 'Skill', 'value': 1},
      {'type': 'Defend', 'value': 1},
    ];
    final out = smithedFaces(faces, {
      '0': const FaceUpgrade(hones: 1, shift: 2),
      '1': const FaceUpgrade(shift: 3),
      '2': const FaceUpgrade(shift: -4),
    });
    expect([for (final f in out) f['value']], [5, 4, 0]);
    expect(out[1].containsKey('smithed'), isFalse);
    expect(out[0]['smithed'], isTrue);
    // Saved only when not 0; read back.
    expect(const FaceUpgrade(hones: 1).toJson().containsKey('shift'), isFalse);
    expect(
      FaceUpgrade.fromJson(const FaceUpgrade(shift: -1).toJson()).shift,
      -1,
    );
    expect(FaceUpgrade.fromJson(const {'hones': 2}).shift, 0);
    expect(const FaceUpgrade(shift: 1).isEmpty, isFalse);
  });

  test('a story save with the Hammersmith\'s work re-saves byte for byte', () {
    // The v1.204 fixture with work on two dice, saved by the code before
    // FaceUpgrade.shift (session_v1_204_smithed_saved.json).
    final json = jsonDecode(
      File('test/fixtures/session_v1_204.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    json['diceUpgrades'] = {
      'starter_die': {
        '0': {'hones': 2, 'element': 'Fire'},
        '2': {'keyword': 'steady', 'recastType': 'Defend'},
      },
      'kelda:iron_die': {
        '1': {'hones': 1, 'keyword': 'cleave'},
      },
    };
    final saved = jsonEncode(PlayerSession.fromJson(json).toJson());
    expect(
      saved,
      File('test/fixtures/session_v1_204_smithed_saved.json')
          .readAsStringSync(),
    );
    expect(saved, isNot(contains('"shift"')));
    // And once more round.
    final again = jsonEncode(
      PlayerSession.fromJson(jsonDecode(saved) as Map<String, dynamic>)
          .toJson(),
    );
    expect(again, saved);
  });

  test('the Deaf Smith\'s deal: the weak face less, the best face more', () {
    const floor = 14;
    final base = run().copyWith(
      floor: floor + 1,
      store: floor,
      freshBargains: true,
      bargainDeals: {floor: TowerBargainDeal.smith.name},
    );
    final hero = towerHeroOf(base, data);
    final faces = towerSmithDealFacesOf(hero)!;
    final before = hero.ownedDice[faces.die]!;
    expect(towerDieUpgradesOf(base, data), isEmpty);
    final took = towerTakeFreshBargain(
      base,
      data,
      floor,
      TowerBargainDeal.smith,
      true,
    );
    final ups = towerDieUpgradesOf(took, data)[faces.die]!;
    expect(ups['${faces.weak}']!.shift, -towerSmithDealLoss);
    expect(ups['${faces.best}']!.shift, towerSmithDealGain);
    final after = towerHeroOf(took, data).ownedDice[faces.die]!;
    expect(
      after[faces.weak]['value'],
      (before[faces.weak]['value'] as num) - towerSmithDealLoss,
    );
    expect(
      after[faces.best]['value'],
      (before[faces.best]['value'] as num) + towerSmithDealGain,
    );
    // The fight's session carries them, and rules 28's Empty Face as a
    // whole-face change (FaceUpgrade.blank).
    final session = towerSessionOf(took, data).upgradesOfDie(faces.die)!;
    expect({
      for (final e in session.entries)
        if (!e.value.blank) e.key: e.value,
    }, ups);
    expect(
      [
        for (final e in session.entries)
          if (e.value.blank) int.parse(e.key),
      ],
      [
        for (var i = 0; i < after.length; i++)
          if (isTowerEmptyFace(after[i])) i,
      ],
    );
  });

  test('the coin sink\'s hones: a shift on an Attack, Defend or Heal face', () {
    final start = run();
    final hero = towerHeroOf(start, data);
    final die = hero.diceId;
    final faces = hero.ownedDice[die]!;
    final basic = [
      for (var i = 0; i < faces.length; i++)
        if (towerSmithTypes.contains(faces[i]['type'])) i,
    ].first;
    final other = [
      for (var i = 0; i < faces.length; i++)
        if (!towerSmithTypes.contains(faces[i]['type'])) i,
    ];
    final honed = start.copyWith(
      smithed: {
        towerSmithKey(die, basic): 2,
        for (final i in other) towerSmithKey(die, i): 1,
      },
    );
    final after = towerHeroOf(honed, data).ownedDice[die]!;
    expect(after[basic]['value'], (faces[basic]['value'] as num) + 2);
    for (final i in other) {
      expect(after[i]['value'], faces[i]['value'], reason: 'face $i');
    }
  });
}
