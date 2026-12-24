// The December review's group 1 (the user's "yes to all the review groups",
// v2.10.45x): each fix with the case that showed it.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/carver_bastion.dart';
import 'package:narrative_data_app/combat/clan_dice.dart';
import 'package:narrative_data_app/combat/face_smithing.dart';
import 'package:narrative_data_app/data/tower/tower_doors.dart';
import 'package:narrative_data_app/data/tower/tower_events.dart';
import 'package:narrative_data_app/data/tower/tower_grudges.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_pouch.dart';
import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_session.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();
  TowerRun start() =>
      towerStart(seed: 3, raceId: 'human', professionId: 'warrior', data: data);

  test("(g) the Carver's Tower Face adds 1 to the Guard, whatever its value",
      () {
    List<Map<String, dynamic>> die(int guard) => [
          {'faceName': 'Slash', 'type': 'Attack', 'value': 1},
          {'faceName': 'Tower Shield', 'type': 'Defend', 'value': guard},
        ];
    for (final guard in [1, 2, 3]) {
      final faces =
          bastionFaces(die(guard), const {}, {BastionSkill.towerFace});
      expect(faces[1]['value'], guard + bastionTowerFaceBonus,
          reason: 'a Guard of $guard');
      expect(faces[1]['faceName'], 'Carved Guard');
    }
  });

  test('(e) the Rival door always brings its rival, grudge or not', () {
    var seen = 0;
    for (var seed = 1; seed <= 300 && seen < 5; seed++) {
      for (var k = 0; k < towerForkFloors.length; k++) {
        final run = towerStart(
                seed: seed,
                raceId: 'human',
                professionId: 'warrior',
                data: data)
            .copyWith(
                floor: towerForkFloors[k] + 1,
                crest: towerForkFloors[k],
                doors: [for (var i = 0; i < k; i++) towerDoorSkipped]);
        final offer = towerDoorOfferOf(run);
        final at = offer.indexOf('rival');
        if (at < 0) continue;
        expect(towerRivalReasonOf(run), isNull, reason: 'a new climb');
        final taken = towerTakeDoor(run, data, at);
        expect(towerEventKindOf(taken), TowerEventKind.rival,
            reason: 'seed $seed fork $k');
        seen++;
      }
    }
    expect(seen, greaterThan(0));
  });

  test("(h) Resonance reads the die's own faces; the smith's work adds on top",
      () {
    const raw = [
      {'faceName': 'Cut', 'type': 'Attack', 'value': 3},
      {'faceName': 'Ward', 'type': 'Defend', 'value': 1},
      {'faceName': 'Blow', 'type': 'Attack', 'value': 5},
    ];
    // Recut: the 3 to 4, the 1 to 0, the 5 as it is.
    final smithed = [
      {...raw[0], 'value': 4},
      {...raw[1], 'value': 0},
      raw[2],
    ];
    final played = resonantFaces(smithed, raw: raw);
    expect([
      for (final f in played) f['value']
    ], [
      4 + resonanceBonus,
      0 + resonanceBonus,
      5,
    ]);
    // Without the die's own faces (the story's), as before: the recut 4
    // no longer resonates.
    expect(resonantFaces(smithed)[0]['value'], 4);
  });

  test("(b) a basic skill's rank reaches the played fight's faces", () {
    final run = start();
    expect(run.basicSkills, isTrue);
    final ranked = run.copyWith(taken: {
      ...run.taken,
      0: const TowerReward(TowerRewardKind.rankUp, id: 'basic_strike'),
    });
    final hero = towerHeroOf(ranked, data);
    final session = towerSessionOf(ranked, data);
    // The fight rolls the data's faces with the session's work in
    // (fight_setup: smithedFaces): the hero's own numbers, every die held.
    for (final MapEntry(key: die, value: held) in hero.ownedDice.entries) {
      expect(smithedFaces(data.facesOf(die), session.upgradesOfDie(die)), held,
          reason: die);
    }
    final faces = smithedFaces(
        data.facesOf(hero.diceId), session.upgradesOfDie(hero.diceId));
    final raw = data.facesOf(hero.diceId);
    for (var i = 0; i < raw.length; i++) {
      final by = raw[i]['type'] == 'Attack' ? 1 : 0;
      expect(faces[i]['value'], (raw[i]['value'] as num) + by, reason: '$i');
    }
    // Unranked, the session carries no work.
    expect(towerSessionOf(run, data).upgradesOfDie(hero.diceId), isNull);
  });

  test("the Gear pouch's line says the count it deals", () {
    for (final calling in ['warrior', 'rogue', 'cleric', 'mage', 'ranger']) {
      final run = towerStart(
              seed: 3, raceId: 'human', professionId: calling, data: data)
          .copyWith(floor: 2);
      final count = towerGearPouchCountOf(run);
      expect(count, calling == 'warrior' || calling == 'rogue' ? 3 : 2,
          reason: calling);
      const pouch = TowerPouch(kind: TowerPouchKind.gear, id: 'gear', tier: 2);
      final hero = towerHeroOf(run, data);
      expect(
          towerDealPouch(run, data, hero, pouch, random: Random(1))
              .offer
              .length,
          count,
          reason: calling);
    }
  });
}
