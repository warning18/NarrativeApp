// The December review's group 1 (the user's "yes to all the review groups",
// v2.10.45x): each fix with the case that showed it.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/dice_faces.dart'
    show isTowerEmptyFace;

import 'package:narrative_data_app/combat/carver_bastion.dart';
import 'package:narrative_data_app/data/tower/tower_doors.dart';
import 'package:narrative_data_app/data/tower/tower_events.dart';
import 'package:narrative_data_app/data/tower/tower_floor_effects.dart';
import 'package:narrative_data_app/data/tower/tower_grudges.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';

import 'package:narrative_data_app/combat/clan_dice.dart';
import 'package:narrative_data_app/combat/face_smithing.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_session.dart';

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();
  TowerRun start() =>
      towerStart(seed: 3, raceId: 'human', professionId: 'warrior', data: data);

  test(
    "(g) the Carver's Tower Face adds 1 to the Guard, whatever its value",
    () {
      List<Map<String, dynamic>> die(int guard) => [
        {'faceName': 'Slash', 'type': 'Attack', 'value': 1},
        {'faceName': 'Tower Shield', 'type': 'Defend', 'value': guard},
      ];
      // A Guard cut to 0 still lands at 2, as before: no climb loses.
      for (final guard in [0, 1, 2, 3]) {
        final faces = bastionFaces(die(guard), const {}, {
          BastionSkill.towerFace,
        });
        expect(
          faces[1]['value'],
          max(2, guard + bastionTowerFaceBonus),
          reason: 'a Guard of $guard',
        );
        expect(faces[1]['faceName'], 'Carved Guard');
      }
    },
  );

  test('(e) the Rival door always brings its rival, grudge or not', () {
    var seen = 0;
    for (var seed = 1; seed <= 300 && seen < 5; seed++) {
      for (var k = 0; k < towerForkFloors.length; k++) {
        final run =
            towerStart(
              seed: seed,
              raceId: 'human',
              professionId: 'warrior',
              data: data,
            ).copyWith(
              floor: towerForkFloors[k] + 1,
              crest: towerForkFloors[k],
              doors: [for (var i = 0; i < k; i++) towerDoorSkipped],
            );
        final offer = towerDoorOfferOf(run);
        final at = offer.indexOf('rival');
        if (at < 0) continue;
        expect(towerRivalReasonOf(run), isNull, reason: 'a new climb');
        final taken = towerTakeDoor(run, data, at);
        expect(
          towerEventKindOf(taken),
          TowerEventKind.rival,
          reason: 'seed $seed fork $k',
        );
        seen++;
      }
    }
    expect(seen, greaterThan(0));
  });

  test(
    "(h) Resonance reads the die's own faces; the smith's work adds on top",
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
      expect(
        [for (final f in played) f['value']],
        [4 + resonanceBonus, 0 + resonanceBonus, 5],
      );
      // A 4 cut to 3 resonates as it did: no climb loses.
      expect(
        resonantFaces(
          [
            {...raw[2], 'value': 3},
          ],
          raw: [
            {...raw[2], 'value': 4},
          ],
        ).single['value'],
        3 + resonanceBonus,
      );
      // Without the die's own faces (the story's), as before: the recut 4
      // no longer resonates.
      expect(resonantFaces(smithed)[0]['value'], 4);
    },
  );

  test("(b) a basic skill's rank reaches the played fight's faces", () {
    final run = start();
    expect(run.basicSkills, isTrue);
    final ranked = run.copyWith(
      taken: {
        ...run.taken,
        0: const TowerReward(TowerRewardKind.rankUp, id: 'basic_strike'),
      },
    );
    final hero = towerHeroOf(ranked, data);
    final session = towerSessionOf(ranked, data);
    // The fight rolls the data's faces with the session's work in
    // (fight_setup: smithedFaces): the hero's own numbers, every die held.
    for (final MapEntry(key: die, value: held) in hero.ownedDice.entries) {
      expect(
        smithedFaces(data.facesOf(die), session.upgradesOfDie(die)),
        held,
        reason: die,
      );
    }
    final faces = smithedFaces(
      data.facesOf(hero.diceId),
      session.upgradesOfDie(hero.diceId),
    );
    final raw = data.facesOf(hero.diceId);
    for (var i = 0; i < raw.length; i++) {
      // Rules 28's Empty Face: no number to rank.
      if (isTowerEmptyFace(faces[i])) continue;
      final by = raw[i]['type'] == 'Attack' ? 1 : 0;
      expect(faces[i]['value'], (raw[i]['value'] as num) + by, reason: '$i');
    }
    // Unranked, the session carries no work but the Empty Face.
    expect(
      (towerSessionOf(run, data).upgradesOfDie(hero.diceId) ?? {}).values.where(
        (u) => !u.blank,
      ),
      isEmpty,
    );
  });

  test("(f) a door's finer chest waits for the next loot table", () {
    final base = start();
    // A loot floor L, the floor before it no loot floor.
    var loot = 0;
    for (var f = 10; f < 25; f++) {
      if (towerLootFloorOf(base.rules, f) &&
          !towerLootFloorOf(base.rules, f - 1)) {
        loot = f;
        break;
      }
    }
    expect(loot, greaterThan(0));
    // Earned on L - 1 (an Elite floor, say): kept, then paid on L.
    final kept = base.copyWith(doorTiers: {loot - 1: 2});
    expect(towerDoorTiersOf(kept.copyWith(floor: loot)), 2);
    // Paid once: the next loot floor after L does not pay it again.
    var next = loot + 1;
    while (!towerLootFloorOf(base.rules, next)) {
      next++;
    }
    expect(towerDoorTiersOf(kept.copyWith(floor: next)), 0);
    // Saved with the climb.
    expect(TowerRun.fromJson(kept.toJson()).doorTiers, {loot - 1: 2});
    // A loot floor jumped over deals nothing: the next one pays.
    expect(
      towerDoorTiersOf(kept.copyWith(floor: next, skippedFloors: [loot])),
      2,
    );
  });

  test(
    "(f) a floor a high Heat empties keeps the door's chest for the next",
    () {
      final heat = [
        for (var h = 0; h <= 5; h++)
          if (towerHeatEmptyFloorsOf(h).isNotEmpty) h,
      ].first;
      final base = towerStart(
        seed: 3,
        raceId: 'human',
        professionId: 'warrior',
        heat: heat,
        data: data,
      );
      final emptied = [
        for (final f in towerHeatEmptyFloorsOf(heat))
          if (towerLootFloorOf(base.rules, f)) f,
      ];
      expect(emptied, isNotEmpty);
      for (final f in emptied) {
        var next = f + 1;
        while (next <= towerTop &&
            (!towerLootFloorOf(base.rules, next) ||
                towerHeatEmptyFloorsOf(heat).contains(next))) {
          next++;
        }
        if (next > towerTop) continue;
        final kept = base.copyWith(doorTiers: {f - 1: 1});
        expect(towerDoorTiersOf(kept.copyWith(floor: next)), 1, reason: '$f');
      }
    },
  );

  test('(f) an Elite speaks of a chest only where one is dealt', () {
    var chest = 0, plain = 0;
    for (var seed = 1; seed <= 40; seed++) {
      for (var floor = 4; floor < towerTop; floor++) {
        final run = towerStart(
          seed: seed,
          raceId: 'human',
          professionId: 'warrior',
          data: data,
        ).copyWith(floor: floor);
        if (!towerFloorOf(run, data).elite) continue;
        final line = towerFloorEffectsOf(
          run,
          data,
        ).firstWhere((e) => e.kind == TowerFloorEffectKind.elite).lineKey;
        final deals = towerLootFloorOf(run.rules, floor);
        deals ? chest++ : plain++;
        expect(
          line,
          deals ? towerArrivalEliteLineKey : towerArrivalElitePlainLineKey,
          reason: 'seed $seed floor $floor',
        );
      }
    }
    expect(chest, greaterThan(0));
    expect(plain, greaterThan(0));
  });
}
