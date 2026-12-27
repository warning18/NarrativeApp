// Tower rules 12, the doors (tower_doors.dart, docs/proposals/
// tower-doors.md): six forks on the landings after floors 3, 7, 12, 17, 22
// and 27, three doors each of different kinds, one always an Event; no
// random floor event or landing store on a fork's floor and the floor after
// it; each door's effect; the door step saved and read back; a save from
// before reads the doors off. Behind towerDoorsLive (off): rules 12 without
// the doors plays as rules 11.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_coins.dart';
import 'package:narrative_data_app/data/tower/tower_doors.dart';
import 'package:narrative_data_app/data/tower/tower_events.dart';
import 'package:narrative_data_app/data/tower/tower_floors.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_rules4.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';

import 'support/tower_data.dart';
import 'support/tower_sweep.dart';

void main() {
  final data = towerDataFromAssets();
  setUp(() => towerDoorsOverride = true);
  tearDown(() => towerDoorsOverride = null);

  TowerRun start({int seed = 7, int rules = 12, int heat = 0}) => towerStart(
        seed: seed,
        raceId: 'human',
        professionId: 'warrior',
        rules: rules,
        heat: heat,
        data: data,
      );

  /// [seed]'s climb standing on fork [k]'s landing, its doors dealt.
  TowerRun atFork(int seed, int k, {int heat = 0}) => towerDealDoors(
        start(seed: seed, heat: heat).copyWith(floor: towerForkFloors[k] + 1),
      );

  /// The first seed whose fork [k] offers door [id].
  (TowerRun, int) withDoor(String id, {int k = 0, int heat = 0}) {
    for (var seed = 1; seed < 400; seed++) {
      final run = atFork(seed, k, heat: heat);
      final i = towerDoorOfferOf(run).indexOf(id);
      if (i >= 0) return (run, i);
    }
    throw StateError('no seed offers $id at fork $k');
  }

  test('rules 12 is built with the doors on, the switch saved per climb', () {
    expect(towerRulesLive, 33);
    expect(towerRulesMax, 33);
    expect(towerDoorRules, 12);
    expect(towerDoorsLive, isTrue);
    expect(start().doorsOn, isTrue);
    expect(start(rules: 11).doorsOn, isFalse);
    // The app's switch: a new live climb plays the doors.
    towerDoorsOverride = null;
    expect(start().doorsOn, isTrue);
    expect(start().rules, 12);
    // A climb saved before the flip (no flag) reads them off and keeps them
    // off when saved again.
    final old = TowerRun.fromJson(start().toJson()..remove('doorsOn'));
    expect(old.doorsOn, isFalse);
    expect(TowerRun.fromJson(old.toJson()).doorsOn, isFalse);
    // Without the doors no step is up and nothing is dealt.
    towerDoorsOverride = false;
    final off = start().copyWith(floor: 4);
    expect(towerDoorPending(off), isFalse);
    expect(towerDoorOfferOf(off), isEmpty);
  });

  test('the forks: after 3, 7, 12, 17, 22, 27, never a gate or a merchant', () {
    expect(towerForkFloors, [3, 7, 12, 17, 22, 27]);
    for (final f in towerForkFloors) {
      expect(towerBudgetOf(f).kind, TowerFloorKind.fight, reason: '$f');
      expect(towerBudgetOf(f + 1).kind, TowerFloorKind.fight, reason: '$f');
      expect(towerShopFloorsOf(12).contains(f), isFalse, reason: '$f');
      expect(towerShopFloorsOf(12).contains(f + 1), isFalse, reason: '$f');
      expect(towerForkAt(f + 1), towerForkFloors.indexOf(f));
      expect(towerForkQuiet(f) && towerForkQuiet(f + 1), isTrue);
    }
    expect(towerForkAt(3), isNull);
    expect(towerForkQuiet(19), isFalse);
  });

  test('three doors of three kinds, one always an Event', () {
    final seen = <String>{};
    for (var seed = 1; seed <= 300; seed++) {
      for (var k = 0; k < towerForkFloors.length; k++) {
        final doors = towerDoorDrawOf(seed, k);
        seen.addAll(doors);
        expect(doors, hasLength(3));
        expect({for (final d in doors) towerDoorKindOf(d)}, hasLength(3));
        expect(
          doors.where((d) => towerDoorKindOf(d) == TowerDoorKind.event),
          hasLength(1),
        );
        // The Stairs' forks (after floors 3 and 7) deal no Elite door; it
        // comes from the fork after floor 12 (towerDoorFirstEliteFork).
        if (k < towerDoorFirstEliteFork) {
          expect(doors, isNot(contains('elite')), reason: 'fork $k');
          expect(
            doors.where((d) => towerDoorKindOf(d) == TowerDoorKind.market),
            hasLength(1),
          );
          expect(doors, contains('rest'));
        }
        // Floor 4 (fork 0): no skip fits under the warden of 5.
        if (k == 0) {
          expect(doors, isNot(contains('rival')));
          expect(doors, isNot(contains('shortcut')));
        }
        expect(
          towerDoorDrawOf(seed, k, testOpen: false),
          isNot(contains('test')),
        );
        // The draw is the seed's: the same every time.
        expect(towerDoorDrawOf(seed, k), doors);
      }
    }
    // The Shrine and the Cache come with the fresher doors only.
    expect(seen, towerDoorIds.keys.toSet()..removeAll(['shrine', 'cache']));
    expect(towerForkFloors[towerDoorFirstEliteFork], 12);
    expect(
      [
        for (var seed = 1; seed <= 300; seed++)
          towerDoorDrawOf(seed, towerDoorFirstEliteFork),
      ].any((d) => d.contains('elite')),
      isTrue,
    );
  });

  test('no double choice: no random event or store on the fork floors', () {
    var before = 0;
    for (var seed = 1; seed <= 200; seed++) {
      for (final f in towerForkFloors) {
        for (final floor in [f, f + 1]) {
          final door = start(seed: seed).copyWith(floor: floor);
          final old = start(seed: seed, rules: 11).copyWith(floor: floor);
          if (towerEventKindOf(old) != null) before++;
          // No door taken (and none on floor f): no event.
          expect(towerEventKindOf(door), isNull, reason: '$seed/$floor');
          // The landing after the floor: no store of its own.
          final chose = door.copyWith(status: TowerStatus.choosing);
          final next = towerOpenStore(
            chose,
            chose.copyWith(status: TowerStatus.climbing, floor: floor + 1),
          );
          expect(next.store, isNull, reason: '$seed/$floor');
        }
      }
    }
    // Rules 11 drew events there.
    expect(before, greaterThan(500));
  });

  test('the door step: dealt on reaching the landing, saved, read back', () {
    final chose = start(seed: 11)
        .copyWith(floor: 7, status: TowerStatus.choosing, offer: const []);
    final landed = towerOpenStore(
      chose,
      chose.copyWith(status: TowerStatus.climbing, floor: 8),
    );
    expect(towerDoorPending(landed), isTrue);
    expect(landed.doorOffer, towerDoorDrawOf(11, 1));
    final back = TowerRun.fromJson(
      jsonDecode(jsonEncode(landed.toJson())) as Map<String, dynamic>,
    );
    expect(jsonEncode(back.toJson()), jsonEncode(landed.toJson()));
    expect(back.doorOffer, landed.doorOffer);
    expect(towerDoorPending(back), isTrue);
    final view = towerDoorViewOf(back, data)!;
    expect(view.fork, 1);
    expect(view.floor, 8);
    expect([for (final d in view.doors) d.id], landed.doorOffer);
    for (var i = 0; i < 3; i++) {
      expect(
        jsonEncode(towerTakeDoor(back, data, i).toJson()),
        jsonEncode(towerTakeDoor(landed, data, i).toJson()),
      );
    }
    final taken = towerTakeDoor(back, data, 0);
    expect(taken.doors, [towerDoorSkipped, landed.doorOffer![0]]);
    expect(taken.doorOffer, isNull);
    expect(towerDoorPending(taken), isFalse);
    // Once taken, nothing more: the same run back.
    expect(identical(towerTakeDoor(taken, data, 1), taken), isTrue);
    // A floor met again (at or below the crest) holds no door.
    expect(towerDoorPending(landed.copyWith(crest: 9)), isFalse);
  });

  test('an old save reads the doors off; an unknown door reads as a rest', () {
    final json = start(rules: 11).toJson();
    expect(json.containsKey('doorsOn'), isFalse);
    expect(json.containsKey('doors'), isFalse);
    final old = TowerRun.fromJson(json);
    expect(old.doorsOn, isFalse);
    expect(old.doors, isEmpty);
    expect(old.doorOffer, isNull);
    expect(towerDoorKindOf('a door from later'), TowerDoorKind.rest);
    final later = TowerRun.fromJson({
      ...start().toJson(),
      'doors': ['a door from later', 'elite'],
    });
    expect(later.doors, ['a door from later', 'elite']);
    expect(towerDoorEliteOf(later.copyWith(floor: 8)), isTrue);
  });

  test('Rest: 30% of max health back (15% at Ash), up to the max', () {
    for (final heat in [0, 5]) {
      final (run, i) = withDoor('rest', heat: heat);
      final hero = towerHeroOf(run, data);
      final hurt = run.copyWith(health: 10);
      final rested = towerTakeDoor(hurt, data, i);
      final share = heat == 5 ? .15 : .30;
      expect(rested.health, 10 + (hero.maxHealth * share).round());
      expect(towerTakeDoor(run, data, i).health, hero.maxHealth);
    }
    expect(towerDoorRestShareOf(towerHeatMax), .15);
    expect(towerDoorRestShareOf(4), .30);
  });

  test('Market: the merchant or the bargain opens on this landing', () {
    for (final id in ['merchant', 'bargain']) {
      final (run, i) = withDoor(id);
      final opened = towerTakeDoor(run, data, i);
      expect(opened.store, towerForkFloors[0]);
      expect(towerStoreKindOf(opened), towerDoorStoreOf(id));
      if (id == 'merchant') {
        expect(
          towerStoreClanOf(opened),
          towerDoorNumbersOf(run.seed, 0).merchantClan,
        );
        final view = towerEventOf(opened, data)!;
        expect(view.storeOpen, isTrue);
        expect(view.kind, TowerEventKind.merchant);
      }
      // Left, the landing's fight: no event (the door was the Market).
      final left = towerLeaveStore(opened);
      expect(towerEventKindOf(left), isNull);
    }
  });

  test('Elite: the foes as a shortcut\'s, a chest tier and 2 coins more', () {
    final (run, i) = withDoor('elite', k: 2);
    final elite = towerTakeDoor(run, data, i);
    expect(towerDoorEliteOf(elite), isTrue);
    final plain = towerFloorsFor(
      run.seed,
      data.enemies,
      heat: run.heat,
      rules: run.rules,
    )[run.floor - 1];
    final fought = towerFloorOf(elite, data);
    final tough = towerShortcutFloor(plain);
    expect(fought.enemyIds, tough.enemyIds);
    expect(fought.elite, tough.elite);
    expect(fought.elitePack, tough.elitePack);
    expect(fought.extra, tough.extra);
    expect(fought.elite || fought.elitePack, isTrue);
    expect(towerDoorTiersOf(elite), towerDoorEliteTiers);
    expect(towerDoorCoinsOf(elite), towerDoorEliteCoins);
    expect(towerLootTierBonusOf(elite), towerDoorEliteTiers);
    // Won: the Elite's coins and 2 more, its XP.
    final won = towerAfterFight(
      elite,
      data,
      won: true,
      healthLeft: elite.health,
    );
    expect(
      won.coins - elite.coins,
      towerCoinsFor(fought) + towerDoorEliteCoins,
    );
    expect(won.xp[elite.floor], 3);
    // Not on the next floor, not behind another door.
    expect(towerDoorEliteOf(elite.copyWith(floor: elite.floor + 1)), isFalse);
    expect(towerDoorTiersOf(elite.copyWith(floor: elite.floor + 1)), 0);
    expect(towerDoorEliteOf(towerTakeDoor(run, data, (i + 1) % 3)), isFalse);
  });

  test(
    'the ranger\'s band: foes eased to floor 9, raised after, rules 12 on',
    () {
      towerDoorsOverride = false;
      TowerRun at(String calling, int rules, int floor) => towerStart(
            seed: 3,
            raceId: 'human',
            professionId: calling,
            rules: rules,
            data: data,
          ).copyWith(floor: floor);
      expect(towerCallingBandScale['ranger'], (9, .93, 1.01));
      for (final (floor, scale) in [
        (1, .93),
        (9, .93),
        (10, 1.01),
        (25, 1.01),
      ]) {
        final twelve = towerFloorOf(at('ranger', 12, floor), data);
        final eleven = towerFloorOf(at('ranger', 11, floor), data);
        expect(
          twelve.foeScale,
          closeTo(eleven.foeScale * scale, 1e-12),
          reason: 'floor $floor',
        );
      }
      // Another calling, and a ranger's climb begun on rules 11: unchanged.
      expect(
        towerFloorOf(at('rogue', 12, 8), data).foeScale,
        closeTo(towerFloorOf(at('rogue', 11, 8), data).foeScale, 1e-12),
      );
      final eleven = at('ranger', 11, 8);
      expect(
        towerCallingBandFloorOf(eleven, towerFloorOf(eleven, data)).foeScale,
        towerFloorOf(eleven, data).foeScale,
      );
    },
  );

  test(
    'a door climb\'s foes: the calling\'s door scale, on door climbs only',
    () {
      for (final calling in ['cleric', 'mage', 'ranger', 'rogue', 'warrior']) {
        TowerRun on(bool doors) {
          towerDoorsOverride = doors;
          return towerStart(
            seed: 3,
            raceId: 'human',
            professionId: calling,
            rules: 12,
            data: data,
          ).copyWith(floor: 6);
        }

        final withDoors = towerFloorOf(on(true), data);
        final without = towerFloorOf(on(false), data);
        expect(
          withDoors.foeScale,
          closeTo(
            without.foeScale * (towerDoorCallingScale[calling] ?? 1),
            1e-12,
          ),
          reason: calling,
        );
      }
      expect(towerDoorCallingScale['mage'], isNull);
    },
  );

  test('Event: the event named on the door plays on this floor', () {
    // A skill test: the setback on the landing; passed, the next floor's
    // loot a tier up (the climb never stood above the test's floor).
    final (test, t) = withDoor('test');
    final tested = towerTakeDoor(test, data, t);
    expect(towerEventKindOf(tested), TowerEventKind.test);
    final passedOn = tested.copyWith(floor: tested.floor + 1);
    expect(towerDoorTiersOf(passedOn), towerDoorTestTiers);
    expect(towerDoorTiersOf(passedOn.copyWith(crest: tested.floor)), 0);
    // No setback left: the door holds no skill test.
    for (var seed = 1; seed < 100; seed++) {
      final spent =
          start(seed: seed).copyWith(floor: 4, setbacks: towerSetbacksPerRun);
      expect(towerDoorOfferOf(spent), isNot(contains('test')));
    }
    // A parley: its guardian the fork's clan.
    final (parley, p) = withDoor('parley', k: 1);
    final talked = towerTakeDoor(parley, data, p);
    expect(towerEventKindOf(talked), TowerEventKind.parley);
    expect(
      towerParleyClanOf(talked),
      towerDoorNumbersOf(parley.seed, 1).clanId,
    );
    // A rival: two floors up when outrun (onto the gate).
    final (rival, r) = withDoor('rival', k: 1);
    final raced = towerTakeDoor(rival, data, r);
    expect(towerEventKindOf(raced), TowerEventKind.rival);
    expect(towerEventOf(raced, data)!.landsOn, 10);
    // A shortcut: the foes made tougher once taken, landing on the gate.
    final (cut, c) = withDoor('shortcut', k: 1);
    final door = towerTakeDoor(cut, data, c);
    expect(towerEventKindOf(door), TowerEventKind.shortcut);
    final view = towerEventOf(door, data)!;
    expect(view.landsOn, 10);
    expect(view.skip, 1);
    final taken = towerChooseShortcut(door, data, true);
    expect(
      towerFloorOf(taken, data).elite || towerFloorOf(taken, data).elitePack,
      isTrue,
    );
    // The door's view names the same.
    final doorView = towerDoorViewOf(cut, data)!.doors[c];
    expect(doorView.event, TowerEventKind.shortcut);
    expect(doorView.landsOn, 10);
  });

  test('the bot climbs with the doors: a door at each fork it stands on', () {
    final kinds = <TowerDoorKind>{};
    for (var seed = 1; seed <= 12; seed++) {
      final run = playTowerRun(
        seed: seed,
        data: data,
        progress: towerAllUnlocked,
        rules: 12,
      );
      expect(run.isOver, isTrue);
      expect(run.doorsOn, isTrue);
      expect(run.doorOffer, isNull);
      final passed = towerForkFloors.where((f) => run.floorsCleared > f).length;
      expect(
        run.doors.length,
        inInclusiveRange(passed - 1, passed + 1),
        reason: 'seed $seed',
      );
      kinds.addAll([
        for (final d in run.doors)
          if (d != towerDoorSkipped) towerDoorKindOf(d),
      ]);
    }
    expect(
      kinds,
      TowerDoorKind.values.toSet()
        ..removeAll([TowerDoorKind.shrine, TowerDoorKind.cache]),
    );
  });

  test('the sweep\'s checks hold on a door climb, saved and read back', () {
    final problems = <String>[];
    for (var seed = 1; seed <= 8; seed++) {
      final progress = seed.isEven ? towerAllUnlocked : const TowerProgress();
      final callings = progress.professions.toList()..sort();
      final rec = sweepClimb(
        seed,
        seed % 3 == 0 ? 3 : 0,
        seed % 4 == 0 ? 'random' : 'greedy',
        seed.isEven ? 'all' : 'none',
        progress,
        callings[seed % callings.length],
        data,
        true,
        rules: 12,
      );
      if (rec['error'] != null) problems.add('seed $seed: ${rec['error']}');
      for (final p in rec['problems'] as List) {
        problems.add('seed $seed: $p');
      }
    }
    expect(problems, isEmpty, reason: problems.take(8).join('\n'));
  });
}
