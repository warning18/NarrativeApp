// Builds and pace (tower_pace.dart; the Player's playtest, the user's go of
// 4 December 2026): four trials, each off by default and saved with the
// climb: the Mage's opening mana, a second die earlier, one stat card a
// Level Up hand, shorter Wardens.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_gear_choice.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_pace.dart';
import 'package:narrative_data_app/data/tower/tower_pouch.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/data/tower/tower_events.dart';
import 'package:narrative_data_app/data/tower/tower_floors.dart';
import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/providers/combat_settings_provider.dart';
import 'package:narrative_data_app/screens/settings_screen.dart';

import 'support/pump.dart';
import 'support/tower_data.dart';
import 'support/tower_defaults.dart';

void main() {
  // The rules as v2.10.161 played them (support/tower_defaults.dart).
  towerPlayV161Defaults();
  tearDownAll(towerPlayLiveDefaults);

  final data = towerDataFromAssets();

  TowerRun start(int seed, {String profession = 'warrior'}) => towerStart(
      seed: seed, raceId: 'human', professionId: profession, data: data);

  /// The Level Up hands dealt on floors 1 to [top] of [run] (each clan
  /// pouch opened, its hand read, then the climb goes on), with the floor
  /// and the dice the hero owned.
  List<({int floor, List<TowerReward> hand, int dice})> levelHands(TowerRun run,
      {int top = 8}) {
    final hands = <({int floor, List<TowerReward> hand, int dice})>[];
    var at = run;
    for (var floor = 1; floor <= top; floor++) {
      final on = at.copyWith(
          floor: floor,
          status: TowerStatus.climbing,
          offer: const [],
          health: towerHeroOf(at.copyWith(floor: floor), data).maxHealth);
      var next = towerAfterFight(on, data, won: true, healthLeft: on.health);
      for (var i = 0; i < 30 && next.status == TowerStatus.choosing; i++) {
        if (next.atPouchStep) {
          final levelUp = next.table == TowerTableKind.levelUp;
          final dice = towerHeroOf(next, data).ownedDice.length;
          next = towerOpenPouch(next, data, 0);
          if (levelUp && next.offer.isNotEmpty) {
            hands.add((floor: floor, hand: next.offer, dice: dice));
          }
        } else if (next.pendingGear != null) {
          next = towerDiscard(next, data);
        } else if (next.checkPending) {
          next = towerResolveCheck(next, data);
        } else {
          next = towerPick(next, data, null);
        }
      }
      at = next;
      if (at.isOver) break;
    }
    return hands;
  }

  test('on since v2.10.162; each saved with the climb as it begins', () {
    // On for a new climb (the user's "all recommended"); this file plays
    // v2.10.161's defaults (support/tower_defaults.dart), so each is off
    // here unless a test turns it on.
    expect([
      towerMageManaLive,
      towerEarlyDieLive,
      towerOneStatCardLive,
      towerShortWardensLive
    ], everyElement(isTrue));
    expect([
      towerMageManaOn,
      towerEarlyDieOn,
      towerOneStatCardOn,
      towerShortWardensOn
    ], everyElement(isFalse));
    final plain = start(3);
    expect(plain.toJson().keys,
        isNot(containsAll(['mageMana', 'earlyDie', 'oneStatCard'])));
    towerMageManaOverride = true;
    towerEarlyDieOverride = true;
    towerOneStatCardOverride = true;
    towerShortWardensOverride = true;
    // Back to v2.10.161's defaults, as the file plays them.
    addTearDown(towerPlayV161Defaults);
    final on = start(3);
    final read = TowerRun.fromJson(
        jsonDecode(jsonEncode(on.toJson())) as Map<String, dynamic>);
    expect([read.mageMana, read.earlyDie, read.oneStatCard, read.shortWardens],
        everyElement(isTrue));
  });

  test('the fight: the Mage\'s mana and a Warden\'s health', () {
    final run = start(5, profession: 'mage');
    final floors = towerFloorsFor(run.seed, data.enemies,
        events: run.events, heat: run.heat, rules: run.rules);
    final warden = floors.firstWhere((f) => f.kind == TowerFloorKind.warden);
    final fight = floors.firstWhere((f) => f.kind == TowerFloorKind.fight);
    expect(warden.modifiersFor('mage', shortWardens: true).healthMultiplier,
        towerWardenHealthScale);
    expect(warden.modifiersFor('mage').healthMultiplier, 1.0);
    expect(
        fight.modifiersFor('mage', shortWardens: true).healthMultiplier, 1.0);
    expect(
        fight
            .modifiersFor('mage',
                mageMana: towerMageOpeningManaOf(true, fight.floor))
            .towerMageMana,
        towerMageOpeningMana);
    expect(fight.modifiersFor('mage').towerMageMana, 0);
    expect(towerMageOpeningManaOf(false, 1), 0);
  });

  test('one stat card a hand: never two; without it, two happen', () {
    var twoOff = 0;
    for (var seed = 1; seed <= 30; seed++) {
      for (final h in levelHands(start(seed))) {
        final stats =
            h.hand.where((c) => c.kind == TowerRewardKind.statPick).length;
        if (stats > 1) twoOff++;
      }
      for (final h in levelHands(start(seed).copyWith(oneStatCard: true))) {
        expect(h.hand.where((c) => c.kind == TowerRewardKind.statPick).length,
            lessThanOrEqualTo(towerHandStatCardsMax),
            reason: 'seed $seed floor ${h.floor}');
      }
    }
    expect(twoOff, greaterThan(0));
  });

  test('a second die earlier: floors 3 to 5 offer one while one is owned', () {
    var offered = 0;
    for (var seed = 1; seed <= 20; seed++) {
      for (final h in levelHands(start(seed).copyWith(earlyDie: true))) {
        final die = h.hand.any((c) => c.kind == TowerRewardKind.die);
        if (towerEarlyDieFloors.contains(h.floor) &&
            h.dice <= towerEarlyDieOwnedMax) {
          expect(die, isTrue, reason: 'seed $seed floor ${h.floor}');
          offered++;
        }
      }
    }
    expect(offered, greaterThan(0));
  });

  testWidgets('the four Settings rows turn their switches off', (tester) async {
    SharedPreferences.setMockInitialValues({});
    usePhone(tester, const Size(412, 860));
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: SettingsScreen())));
    await tester.pump();
    for (final (key, provider) in [
      ('tower_mage_mana_setting', towerMageManaProvider),
      ('tower_early_die_setting', towerEarlyDieProvider),
      ('tower_one_stat_card_setting', towerOneStatCardProvider),
      ('tower_short_wardens_setting', towerShortWardensProvider),
    ]) {
      final row = find.byKey(Key(key));
      await tester.scrollUntilVisible(row, 200,
          scrollable: find.byType(Scrollable).first);
      expect(container.read(provider), isTrue);
      await tester.tap(row);
      await tester.pump();
      expect(container.read(provider), isFalse, reason: key);
    }
  });
}
