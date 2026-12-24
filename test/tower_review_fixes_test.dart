// The December review's group 1 (the user's "yes to all the review groups",
// v2.10.45x): each fix with the case that showed it.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/carver_bastion.dart';
import 'package:narrative_data_app/combat/clan_dice.dart';
import 'package:narrative_data_app/combat/dice_faces.dart'
    show isBasicFace, isOpenSkillFace;
import 'package:narrative_data_app/combat/face_smithing.dart';
import 'package:narrative_data_app/data/tower/tower_doors.dart';
import 'package:narrative_data_app/data/tower/tower_events.dart';
import 'package:narrative_data_app/data/tower/tower_grudges.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_pouch.dart';
import 'package:narrative_data_app/data/tower/tower_rare_cards.dart';
import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_session.dart';
import 'package:narrative_data_app/data/tower/tower_skill_face.dart';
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

  test("(c) a skill placed on a face takes that face only: the rest stay put",
      () {
    towerSkillFaceOverride = true;
    addTearDown(() => towerSkillFaceOverride = false);
    for (final (race, calling) in [
      ('voidkin', 'mage'),
      ('dwarf', 'cleric'),
      ('human', 'rogue'),
    ]) {
      final start =
          towerStart(seed: 5, raceId: race, professionId: calling, data: data);
      final hero = towerHeroOf(start, data);
      final before = hero.diceSkillAssignments;
      // A face holding a skill, and a card the die can take there.
      final held = [
        for (final MapEntry(:key, :value) in before.entries)
          if (value.isNotEmpty) int.parse(key),
      ]..sort();
      expect(held.length, greaterThanOrEqualTo(2), reason: calling);
      final card = data.skills.keys.firstWhere((id) =>
          id != 'heavy_attack' &&
          !hero.unlockedSkillIds.contains(id) &&
          (data.skills[id] as Map)['manaCost'] == null &&
          (data.skills[id] as Map)['restrictedProfessionID'] != 'basic' &&
          towerSkillFaceIndexes(hero.diceFaces, before, id, data.skills)
              .contains(held.first));
      final run = start.copyWith(floor: 2, taken: {
        ...start.taken,
        1: TowerReward(TowerRewardKind.skill, id: card),
      });
      expect(towerPendingSkillOf(run, data), card, reason: calling);
      final placed = towerPlaceSkill(run, data, held.first);
      final after = towerHeroOf(placed, data).diceSkillAssignments;
      expect(after['${held.first}'], card, reason: calling);
      for (final f in held.skip(1)) {
        expect(after['$f'], before['$f'], reason: '$calling face $f');
      }
    }
  });

  test("(c) the preselected face: an empty Skill face before a learnt skill",
      () {
    var cases = 0;
    for (final MapEntry(key: die, value: record) in data.dice.entries) {
      final faces = [
        for (final f in (record as Map)['faces'] as List? ?? const [])
          Map<String, dynamic>.from(f as Map),
      ];
      final open = [
        for (var i = 0; i < faces.length; i++)
          if (isOpenSkillFace(faces[i])) i,
      ];
      if (open.length < 2) continue;
      final held = {'${open.first}': 'warrior_power_strike'};
      for (final skill in data.skills.keys) {
        if (!towerSkillFaceIndexes(faces, held, skill, data.skills)
            .contains(open[1])) {
          continue;
        }
        cases++;
        final pick = towerBestSkillFace(faces, held, skill, data.skills,
            damage: 6, maxHealth: 40);
        expect(held.containsKey('$pick'), isFalse,
            reason: '$die $skill: face $pick overwrites Power Strike');
        expect(isOpenSkillFace(faces[pick]), isTrue, reason: '$die $skill');
      }
    }
    expect(cases, greaterThan(50));
    // No empty Skill face: a plain face before a learnt skill.
    final plain = [
      for (final f in (data.dice['starter_die'] as Map)['faces'] as List)
        Map<String, dynamic>.from(f as Map),
    ];
    final skillFaces = [
      for (var i = 0; i < plain.length; i++)
        if (isOpenSkillFace(plain[i])) i,
    ];
    final full = {for (final i in skillFaces) '$i': 'warrior_power_strike'};
    if (skillFaces.length == 1) {
      final pick = towerBestSkillFace(
          plain, full, 'warrior_rockfall', data.skills,
          damage: 6, maxHealth: 40);
      if (pick >= 0 && !full.containsKey('$pick')) {
        expect(isBasicFace(plain[pick]), isTrue);
      }
    }
  });

  test('the Gear pouch deals its count, never short; its line says it', () {
    for (final calling in ['warrior', 'rogue', 'cleric', 'mage', 'ranger']) {
      final run = towerStart(
              seed: 3, raceId: 'human', professionId: calling, data: data)
          .copyWith(floor: 19);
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
      // Every piece owned: the supplies fill it to its count.
      hero.ownedItemIds.addAll(data.items.keys);
      final full = towerDealPouch(run, data, hero, pouch, random: Random(1));
      expect(full.offer.length, count, reason: '$calling, all owned');
      expect(
          full.offer.map((c) => c.kind), everyElement(TowerRewardKind.bundle));
    }
  });
}
