// The December review's group 1 (the user's "yes to all the review groups",
// v2.10.45x): each fix with the case that showed it.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/carver_bastion.dart';
import 'package:narrative_data_app/data/tower/tower_doors.dart';
import 'package:narrative_data_app/data/tower/tower_events.dart';
import 'package:narrative_data_app/data/tower/tower_grudges.dart';
import 'package:narrative_data_app/data/tower/tower_rare_cards.dart';
import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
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

  test('(i) Grudge counts every bargain taken, all six kinds', () {
    const grudge = TowerReward(TowerRewardKind.rare, id: towerRareGrudge);
    final run = start().copyWith(
        floor: 12,
        setbacks: 1,
        // The Tally-Clerk's cut (counted before) and two other bargains
        // (the Deaf Smith's, the Courtier's: not counted before).
        bargains: {
          3: 5,
          5: 0
        },
        bargainTaken: {
          7,
          9
        },
        levelUps: {
          6: [grudge]
        });
    expect(towerBargainFloorsOf(run), {3, 7, 9});
    expect(towerGrudgePointsOf(run), 1 + 3);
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
}
