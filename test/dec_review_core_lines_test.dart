// The Core lines of #1842 (the December review's low entries): the climb.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/combat/fight_recap.dart';
import 'package:narrative_data_app/data/tower/tower_bargains.dart';
import 'package:narrative_data_app/data/tower/tower_coin_sink.dart';
import 'package:narrative_data_app/data/tower/tower_coins.dart';
import 'package:narrative_data_app/data/tower/descent_map.dart';
import 'package:narrative_data_app/data/tower/descent_stops.dart';
import 'package:narrative_data_app/data/tower/tower_death_line.dart';
import 'package:narrative_data_app/data/tower/tower_descent.dart';
import 'package:narrative_data_app/data/tower/tower_discovery.dart';
import 'package:narrative_data_app/data/tower/tower_events.dart';
import 'package:narrative_data_app/data/tower/tower_first_legate.dart';
import 'package:narrative_data_app/data/tower/tower_grudges.dart';
import 'package:narrative_data_app/data/tower/tower_levelup_loot.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_recap.dart';
import 'package:narrative_data_app/data/tower/tower_rules4.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/l10n/app_strings.dart';

import 'package:narrative_data_app/screens/tower/tower_bonfire.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_providers.dart';
import 'package:narrative_data_app/screens/tower/tower_foe_banner.dart';

import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();

  TowerRun climb(int seed, int floor, {int rules = towerRulesLive}) =>
      towerStart(
        seed: seed,
        raceId: 'human',
        professionId: 'warrior',
        clanId: 'vigil',
        unlocksOwned: 0,
        events: towerEventsLive,
        rules: rules,
        data: data,
      ).copyWith(floor: floor);

  /// The first climb whose [floor] holds [kind] as it stands.
  TowerRun withEvent(
    int floor,
    TowerEventKind kind, [
    TowerRun Function(TowerRun run)? as,
  ]) {
    for (var seed = 1; seed < 4000; seed++) {
      var run = climb(seed, floor);
      if (as != null) run = as(run);
      if (towerEventOf(run, data)?.kind == kind) return run;
    }
    fail('no $kind on floor $floor');
  }

  group('a rival', () {
    test('is never brought in by the floor\'s own kills', () {
      // A rival drawn, hidden for lack of a reason: one kill short of it.
      final shown = withEvent(
        6,
        TowerEventKind.rival,
        (run) => run.copyWith(slain: {'x': towerHunterKills}),
      );
      final foe = towerFloorOf(shown, data).enemyIds.first;
      final hidden = shown.copyWith(slain: {foe: towerHunterKills - 1});
      expect(towerEventOf(hidden, data)?.kind, isNot(TowerEventKind.rival));
      final won = towerAfterFight(
        hidden,
        data,
        won: true,
        healthLeft: 20,
        rounds: 1,
      );
      expect(won.lastEvent, isNull);
      // Announced, a fast win still counts.
      final fast = towerAfterFight(
        shown,
        data,
        won: true,
        healthLeft: 20,
        rounds: 1,
      );
      expect(fast.lastEvent?.passed, isTrue);
    });
  });

  group('after a fall', () {
    test('a hex already fought is not paid twice', () {
      final hexed = climb(3, 8).copyWith(
        gambles: {
          7: const [towerHexMark],
        },
      );
      expect(towerHexedOf(hexed), isTrue);
      expect(towerHexedOf(hexed.copyWith(crest: 9)), isFalse);
    });

    test('the map scrap announces no store on a floor climbed again', () {
      var stores = 0;
      for (var seed = 1; seed < 120; seed++) {
        final run = climb(seed, 7);
        for (var floor = 7; floor < 10; floor++) {
          final fresh = towerMapEventKindAt(run, floor);
          if (fresh == TowerEventKind.merchant ||
              fresh == TowerEventKind.bargain) {
            stores++;
          }
          expect(towerMapEventKindAt(run.copyWith(crest: 9), floor), isNull);
        }
      }
      expect(stores, greaterThan(10));
    });

    // One floor on rules 25, up to three on a climb begun before.
    for (final rules in [towerReplayOneRules, towerReplayOneRules - 1]) {
      test(
        'the pedlar asks again on the landings climbed again, rules $rules',
        () {
          for (var seed = 1; seed < 4000; seed++) {
            final run = climb(
              seed,
              9,
              rules: rules,
            ).copyWith(pedlarAsked: {3, 7, 8, 9});
            if (towerEventOf(run, data)?.kind != TowerEventKind.test) continue;
            final next = towerAfterEvent(
              run,
              run.copyWith(status: TowerStatus.climbing, floor: 10),
              data,
            );
            final landed = next.checkPending
                ? towerResolveCheck(next, data)
                : next;
            if (landed.floor > (rules < towerReplayOneRules ? 8 : 9)) continue;
            expect(landed.pedlarAsked, {
              for (final f in run.pedlarAsked)
                if (f < landed.floor) f,
            });
            expect(landed.pedlarAsked, contains(3));
            expect(landed.pedlarAsked, isNot(contains(9)));
            return;
          }
          fail('no fall from floor 9');
        },
      );
    }
  });

  test('a Level Up earned by the talk of floor 29 is dealt before the top', () {
    var talked = 0;
    for (var seed = 1; seed < 4000 && talked < 3; seed++) {
      final run = climb(seed, 29).copyWith(xp: {1: 100000});
      final event = towerEventOf(run, data);
      if (event?.kind != TowerEventKind.parley) continue;
      final next = towerChooseParley(run, data, true);
      if (next.lastEvent?.passed != true) continue;
      talked++;
      expect(next.status, TowerStatus.choosing);
      expect(next.table, TowerTableKind.levelUp);
      expect(towerLevelUpsPending(next), greaterThan(0));
    }
    expect(talked, 3);
  });

  group('the floor-10 boss beaten, the climb left at its table', () {
    final left = climb(
      3,
      10,
    ).copyWith(status: TowerStatus.abandoned, leftAtTable: true);

    test('opens Embers, the oaths and the plain Legate', () {
      final after = const TowerProgress().afterRun(left);
      expect(after.embersOpen, isTrue);
      expect(towerOathsLateFor(after), isFalse);
      expect(towerFirstLegateFor(after), isFalse);
    });

    test('left before the win, nothing opens', () {
      final after = const TowerProgress().afterRun(
        left.copyWith(leftAtTable: false),
      );
      expect(after.embersOpen, isFalse);
      expect(towerOathsLateFor(after), isTrue);
    });
  });

  group('the death', () {
    TowerKiller killer(int floor, {String kind = 'beast', String tick = ''}) =>
        TowerKiller(
          floor: floor,
          foeId: 'x',
          cause: TowerDeathCause.plain,
          foeKind: kind,
          tick: tick,
        );

    test('by a burn is a status death, its line the fire\'s', () {
      const burn = FightHeroHit(foe: -1, skill: 'burn', damage: 3, round: 2);
      expect(burn.isStatus, isTrue);
      expect(towerDeathGroupsOf(killer(7, tick: 'burn')), ['fire', 'generic']);
    });

    test(
      'in a Descent never speaks of the Tower\'s wardens, halls or Crown',
      () {
        expect(towerDeathGroupsOf(killer(6), descent: true), ['warden']);
        for (var depth = 1; depth <= 24; depth++) {
          if (depth == 6) continue;
          for (final kind in ['beast', 'person', '']) {
            for (var seed = 0; seed < 60; seed++) {
              final key = towerDeathLineKeyOf(
                killer(depth, kind: kind),
                seed,
                descent: true,
              );
              expect(key, isNot(matches('_(warden|boss|early|mid|top)_')));
              final words = trFor(AppLanguage.en, key);
              expect(
                words,
                isNot(matches(RegExp('stair|Tower|landing|Crown'))),
              );
            }
          }
        }
      },
    );
  });

  group('the smiths', () {
    TowerRun smith({bool decFixes = true}) =>
        climb(3, 21).copyWith(decFixes: decFixes);

    test('count a face\'s hones by its own number, not its ranks\'', () {
      for (final decFixes in [true, false]) {
        final run = smith(decFixes: decFixes);
        final hero = towerHeroOf(run, data);
        final die = towerSmithDiceOf(hero).first;
        final printed = data.facesOf(die);
        final i = printed.indexWhere(
          (f) => towerSmithTypes.contains(f['type']) && f['value'] == 1,
        );
        expect(i, isNonNegative, reason: '$die has a face of 1');
        // Two ranks of Strike or Guard on it.
        hero.ownedDice[die] = [
          for (final (n, f) in hero.ownedDice[die]!.indexed)
            n == i ? {...f, 'value': 3} : f,
        ];
        final face = towerSmithFacesOf(run, hero, 0, data)[i];
        expect(face.value, 3, reason: 'the number shown stays');
        expect(
          face.honesLeft,
          decFixes ? 1 : 3,
          reason: decFixes ? null : 'a climb begun before keeps its count',
        );
      }
    });

    test('the Deaf Smith never cuts nor raises a face a skill covers', () {
      final run = smith();
      final hero = towerHeroOf(run, data)..diceSkillAssignments = {};
      final plain = towerSmithDealFacesOf(hero, run)!;
      hero.diceSkillAssignments = {'${plain.weak}': 'warrior_thornwall'};
      expect(towerSmithDealFacesOf(hero, run)?.weak, isNot(plain.weak));
      hero.diceSkillAssignments = {'${plain.best}': 'warrior_thornwall'};
      expect(towerSmithDealFacesOf(hero, run)?.best, isNot(plain.best));
      // A climb begun before keeps its deal.
      expect(towerSmithDealFacesOf(hero, smith(decFixes: false)), plain);
    });
  });

  testWidgets(
    'Purse\'s pedlar asks at a merchant\'s fire too, before the fight',
    (tester) async {
      late TowerRun run;
      for (var seed = 1; ; seed++) {
        run = TowerRun.fromJson({
          ...climb(seed, 7).toJson(),
          'perks': [towerPerkPurse],
        }).copyWith(store: 6, coins: 30, potions: 0);
        final event = towerEventOf(run, data);
        if (event?.kind == TowerEventKind.merchant && event!.storeOpen) break;
      }
      mockTts();
      SharedPreferences.setMockInitialValues({
        towerRunPrefsKey: jsonEncode(run.toJson()),
        'tutorial_enabled': false,
        'tower_arrival_seen': '${run.seed}:${run.floor}',
      });
      usePhone(tester, const Size(412, 900));
      towerBonfireOn = true;
      addTearDown(() => towerBonfireOn = false);
      var fights = 0;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            towerFightLauncherProvider.overrideWithValue((_, __, ___) async {
              fights++;
              return null;
            }),
          ],
          child: const MediaQuery(
            data: MediaQueryData(disableAnimations: true),
            child: MaterialApp(home: TowerFloorScreen()),
          ),
        ),
      );
      await settleRounds(tester, rounds: 30, realMs: 20);
      tester.widget<TowerFoeBanner>(find.byType(TowerFoeBanner)).onEnter();
      await settleRounds(tester, rounds: 30, realMs: 20);
      expect(fights, 0);
      expect(find.byKey(const Key('tower_pedlar_dialog')), findsOneWidget);
      await tester.tap(find.byKey(const Key('tower_pedlar_no')));
      await settleRounds(tester, rounds: 30, realMs: 20);
      tester.widget<TowerFoeBanner>(find.byType(TowerFoeBanner)).onEnter();
      await settleRounds(tester, rounds: 30, realMs: 20);
      expect(fights, 1, reason: 'asked once, then the fight');
    },
  );

  test(
    'a lost path or a bridge is drawn only where there is another branch',
    () {
      var alone = 0, branched = 0, old = 0;
      for (var seed = 1; seed <= 60; seed++) {
        final map = descentMapOf(seed);
        final start = descentStart(
          seed: seed,
          raceId: 'human',
          professionId: 'warrior',
          data: data,
        );
        for (final up in map.nodes.values) {
          for (final id in up.next) {
            final node = map.nodes[id]!;
            if (node.kind != DescentNodeKind.event) continue;
            final run = start.copyWith(
              floor: node.depth,
              path: [
                // As many depths as stand above; the last two are read.
                for (var d = 1; d < up.depth; d++) up.id,
                up.id,
                node.id,
              ],
              status: TowerStatus.climbing,
              decFixes: true,
            );
            bool leads(TowerRun r) => const {
              DescentEvent.lostPath,
              DescentEvent.bridge,
            }.contains(descentEventAt(r, node));
            final before = run.copyWith(decFixes: false);
            if (up.next.length > 1) {
              expect(descentEventAt(run, node), descentEventAt(before, node));
              if (leads(run)) branched++;
              continue;
            }
            expect(leads(run), isFalse, reason: '$seed ${node.id}');
            // The choices that wait are the drawn event's.
            final view = descentStopOf(run)!;
            expect(view.event, descentEventAt(run, node));
            expect(view.options, descentOptionCountOf(view.event!));
            alone++;
            if (leads(before)) old++;
          }
        }
      }
      expect(alone, greaterThan(0));
      expect(branched, greaterThan(0));
      expect(old, greaterThan(0), reason: 'a descent begun before keeps it');
    },
  );

  test('#1757: a Hex makes a new descent\'s next fight stronger', () {
    final start = descentStart(
      seed: 5,
      raceId: 'human',
      professionId: 'warrior',
      data: data,
    );
    var at = start.copyWith(decFixes: true, status: TowerStatus.climbing);
    while (at.floor < 4) {
      at = at.copyWith(
        floor: at.floor + 1,
        path: [...at.path, descentMapOfRun(at).nextOf(at.path.last).first.id],
      );
    }
    final hexed = at.copyWith(
      gambles: {
        3: const [towerHexMark],
      },
    );
    expect(towerHexedOf(hexed), isTrue);
    final plain = towerFloorOf(at, data).foeScale;
    expect(
      towerFloorOf(hexed, data).foeScale,
      closeTo(plain * towerHexFoeScale, 1e-9),
    );
    expect(towerFloorOf(hexed, data).enemyIds, towerFloorOf(at, data).enemyIds);
    // Paid once: the depth below is as it was.
    expect(towerHexedOf(hexed.copyWith(floor: 5)), isFalse);
    // A descent begun before keeps its fights.
    expect(towerFloorOf(hexed.copyWith(decFixes: false), data).foeScale, plain);
  });
}
