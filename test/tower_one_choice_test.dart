// One choice a screen (the user's rule of 3 December 2026; the screens
// approved on 4 December): a landing's steps come one at a time, in a fixed
// order (doors, the store, the event's choice, the pedlar, the fight), and
// the store sells one good at a time (towerStoreGoodsOf). Nothing here
// changes a rule.
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_coins.dart';
import 'package:narrative_data_app/data/tower/tower_doors.dart';
import 'package:narrative_data_app/data/tower/tower_events.dart';
import 'package:narrative_data_app/data/tower/tower_gear_choice.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_one_choice.dart';
import 'package:narrative_data_app/data/tower/tower_pouch.dart';
import 'package:narrative_data_app/data/tower/tower_rules4.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/screens/tower/tower_providers.dart';

import 'support/tower_data.dart';
import 'support/tower_old_rules.dart';

void main() {
  // Written with the rules of v2.10.200 off (test/support/tower_old_rules.dart).
  towerPinRulesOff();
  final data = towerDataFromAssets();

  TowerRun start(
    int seed, {
    bool sink = false,
    List<String> perks = const [],
  }) =>
      towerStart(
        seed: seed,
        raceId: 'human',
        professionId: 'warrior',
        events: towerEventsLive,
        perks: perks,
        data: data,
      ).copyWith(coinSink: sink);

  /// [run] won on [floor] and its tables left: the next landing.
  TowerRun landAfter(TowerRun run, int floor) {
    final on = run.copyWith(
      floor: floor,
      status: TowerStatus.climbing,
      offer: const [],
      health: towerHeroOf(run.copyWith(floor: floor), data).maxHealth,
    );
    var next = towerAfterFight(on, data, won: true, healthLeft: on.health);
    for (var i = 0; i < 20 && next.status == TowerStatus.choosing; i++) {
      next = next.atPouchStep
          ? towerOpenPouch(next, data, 0)
          : next.pendingGear != null
              ? towerDiscard(next, data)
              : next.checkPending
                  ? towerResolveCheck(next, data)
                  : towerPick(next, data, null);
    }
    return next;
  }

  /// Landings of the first seeds, every floor, with 100 coins.
  Iterable<TowerRun> landings({
    bool sink = false,
    int seeds = 40,
    List<String> perks = const [],
  }) sync* {
    for (var seed = 1; seed <= seeds; seed++) {
      final run = start(seed, sink: sink, perks: perks);
      for (var floor = 1; floor < towerTop; floor++) {
        final at = landAfter(run, floor);
        if (at.status == TowerStatus.climbing) yield at.copyWith(coins: 100);
      }
    }
  }

  test('a landing is at one step, in the fixed order', () {
    final seen = <TowerLandingStep>{};
    for (final run in landings()) {
      final step = towerLandingStepOf(run, data)!;
      seen.add(step);
      final view = towerEventOf(run, data);
      if (towerDoorPending(run)) {
        expect(step, TowerLandingStep.doors);
        continue;
      }
      final choice = view != null &&
          view.accepted == null &&
          (view.kind == TowerEventKind.shortcut ||
              view.kind == TowerEventKind.parley ||
              (view.kind == TowerEventKind.bargain && view.storeOpen));
      if (choice) {
        expect(step, TowerLandingStep.event);
        continue;
      }
      if (view?.kind == TowerEventKind.merchant && view!.storeOpen) {
        expect(step, TowerLandingStep.store);
        // Left: the store is over; the landing's own event (if it asks a
        // choice) or the fight comes next.
        expect(
          towerLandingStepOf(towerLeaveStore(run), data),
          isIn([TowerLandingStep.event, TowerLandingStep.fight]),
        );
        continue;
      }
      expect(
        step,
        TowerLandingStep.fight,
        reason:
            'seed ${run.seed} floor ${run.floor} ${view?.kind} accepted ${view?.accepted} open ${view?.storeOpen}',
      );
    }
    expect(
      seen,
      containsAll(
        TowerLandingStep.values.toSet()
          ..remove(TowerLandingStep.pedlar)
          // A trial's step (tower_skill_face_test), off here.
          ..remove(TowerLandingStep.placeSkill),
      ),
    );
  });

  test('a fight begun, a table or the end: no landing step', () {
    final run = start(3);
    expect(
      towerLandingStepOf(run.copyWith(fightBegun: true), data),
      TowerLandingStep.fight,
    );
    expect(
      towerLandingStepOf(
        run.copyWith(status: TowerStatus.choosing, offer: const []),
        data,
      ),
      isNull,
    );
    expect(
      towerLandingStepOf(run.copyWith(status: TowerStatus.dead), data),
      isNull,
    );
  });

  test('the pedlar is asked once a landing, bought or declined; saved', () {
    // Purse on rules 4 or later: the pedlar sells on any landing; the first
    // landing with no other step asks it.
    final run = landings(
      perks: [towerPerkPurse],
      seeds: 5,
    ).firstWhere((r) => towerLandingStepOf(r, data) == TowerLandingStep.pedlar);
    expect(towerCanBuyPotion(run), isTrue);
    expect(towerLandingStepOf(run, data), TowerLandingStep.pedlar);
    final declined = towerDeclinePedlar(run);
    expect(declined.pedlarAsked, {run.floor});
    expect(towerLandingStepOf(declined, data), TowerLandingStep.fight);
    expect(identical(towerDeclinePedlar(declined), declined), isTrue);
    final bought = towerBuyPotion(run);
    expect(bought.potions, run.potions + 1);
    expect(towerLandingStepOf(bought, data), TowerLandingStep.fight);
    // The next landing asks again.
    expect(
      towerLandingStepOf(declined.copyWith(floor: run.floor + 1), data),
      TowerLandingStep.pedlar,
    );
    final read = TowerRun.fromJson(
      jsonDecode(jsonEncode(declined.toJson())) as Map<String, dynamic>,
    );
    expect(read.pedlarAsked, {run.floor});
    expect(run.toJson().containsKey('pedlarAsked'), isFalse);
  });

  test('the store sells one good at a time: its menu', () {
    TowerRun? merchant;
    for (final run in landings(sink: true, seeds: 80)) {
      if (towerStoreKindOf(run) == TowerEventKind.merchant && run.floor >= 21) {
        merchant = run;
        break;
      }
    }
    expect(merchant, isNotNull, reason: 'no late merchant found');
    final run = merchant!;
    final goods = towerStoreGoodsOf(run, data);
    expect(goods.map((g) => g.kind), [
      TowerStoreGoodKind.salve,
      TowerStoreGoodKind.potions,
      TowerStoreGoodKind.boon,
      TowerStoreGoodKind.smith,
    ]);
    expect(goods.every((g) => !g.soldOut), isTrue);
    // The first boon bought and taken: the next extra boon is on the menu.
    final boon = towerTakeStallBoon(
      towerBuy(run, data, towerStallBoonId).copyWith(coins: 100),
      0,
    );
    final after = towerStoreGoodsOf(boon, data);
    expect(
      after.firstWhere((g) => g.kind == TowerStoreGoodKind.boon).soldOut,
      isTrue,
    );
    final extra = after.firstWhere(
      (g) => g.kind == TowerStoreGoodKind.extraBoon,
    );
    expect(extra.id, '${towerStallBoonId}2');
    expect(extra.price, towerExtraBoonPrice(boon));
    // Left: no store, no goods.
    expect(towerStoreGoodsOf(towerLeaveStore(run), data), isEmpty);
    // Without the coin sink: no extra boon, no smith.
    final plain = towerStoreGoodsOf(run.copyWith(coinSink: false), data);
    expect(plain.map((g) => g.kind), [
      TowerStoreGoodKind.salve,
      TowerStoreGoodKind.potions,
      TowerStoreGoodKind.boon,
    ]);
  });

  test(
    'the controller: Fight with a die, the pedlar declined, both saved',
    () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      SharedPreferences.setMockInitialValues({});
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final tower = container.read(towerProvider.notifier);
      final run = await tower.start(
        data: data,
        raceId: 'human',
        professionId: 'warrior',
        seed: 9,
      );
      // The die in play: nothing to change, the run as it is.
      final same = await tower.fight(run.dieChoice!, data: data);
      expect(same, run);
      // A die it doesn't own: nothing chosen.
      final none = await tower.fight('no_such_die', data: data);
      expect(none!.dieChoice, run.dieChoice);
      await tower.declinePedlar();
      expect(container.read(towerProvider).value!.run!.pedlarAsked, {
        run.floor,
      });
    },
  );
}
