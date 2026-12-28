// QA guard (the Manager's, 28 December 2026): in every store a player can
// reach, in the Tower and in the Green Descent, every ware has its words in
// both languages, and a ware that promises a choice opens it before the
// player can leave. From 2.10.470 to 2.10.539 a Descent's trader took the
// coins of his boon ("your pick of three") and showed no card, and a rare
// merchant's wares would have read as raw keys ("tower_merchant_skill_fuse").
//
// The stores are those the bot meets on real climbs and descents: a new kind of
// keeper, bargain or ware is met here by itself.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/descent_stops.dart';
import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_coins.dart'
    show towerStallBoonId;
import 'package:narrative_data_app/data/tower/tower_descent.dart';
import 'package:narrative_data_app/data/tower/tower_events.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_one_choice.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/screens/tower/tower_bonfire.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_market_screen.dart';

import 'support/bundle.dart';
import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

/// A key of app_strings shown as it is: no word of the game is written so.
final _rawKey = RegExp(r'\b[a-z]+(_[a-z0-9]+)+\b');

void main() {
  freshBundlePerTest();
  setUpAll(loadAppFonts);
  setUp(() => towerBonfireOn = towerMarketScreenOn = true);
  tearDown(() => towerBonfireOn = towerMarketScreenOn = false);
  final data = towerDataFromAssets();

  /// Each kind of store met, by mode, place and keeper (or bargain), as it
  /// opens: nothing bought, the purse full.
  final Map<String, TowerRun> stores = () {
    final met = <String, TowerRun>{};
    // The Descent's four keepers at the fire: its walk goes on past 260
    // seeds until each is met (2.10.543, the simulator playing the app's
    // fight: the relic seller came first at seed 378; QA's OK), stopping at
    // 1,000. One still not met fails the check below.
    const descentKeepers = [
      'descent fire bearded',
      'descent fire skillSeller',
      'descent fire diceSeller',
      'descent fire relicSeller',
    ];
    for (final descent in [false, true]) {
      for (var seed = 1;
          seed <= 260 ||
              (descent &&
                  seed <= 1000 &&
                  !descentKeepers.every(met.containsKey));
          seed++) {
        playTowerRun(
            seed: seed,
            data: data,
            descent: descent,
            progress: towerAllUnlocked,
            onEvent: (run, _) {
              final floor = run.store;
              final kind = towerStoreKindOf(run);
              if (floor == null || kind == null) return;
              // The store is what the page shows (no skill to place first).
              if (!descent &&
                  towerLandingStepOf(run, data) != TowerLandingStep.store &&
                  kind != TowerEventKind.bargain) {
                return;
              }
              final mode = descent ? 'descent' : 'tower';
              final place = towerIsMarketAt(run, floor) ? 'market' : 'fire';
              final who = kind == TowerEventKind.bargain
                  ? 'bargain'
                  : towerKeeperOf(run, floor).name;
              met.putIfAbsent(
                  '$mode $place $who',
                  () => TowerRun.fromJson({
                        ...run.toJson()
                          ..remove('stallOffer')
                          ..remove('stallBoons')
                          ..remove('stallExtra')
                          ..remove('last'),
                        'coins': 999,
                        'bought': {
                          for (final e in run.bought.entries)
                            if (e.key != floor) '${e.key}': e.value
                        },
                      }));
            });
      }
    }
    // The pool's bargain, which the bot never strikes.
    for (var seed = 1; !met.containsKey('descent fire bargain'); seed++) {
      final start = descentStart(
          seed: seed, raceId: 'human', professionId: 'mage', data: data);
      final map = descentMapOfRun(start);
      for (final node in map.nodes.values) {
        final path = [node.id];
        for (var up = node; up.depth > 1;) {
          up = map.nodes.values.firstWhere(
              (n) => n.depth == up.depth - 1 && n.next.contains(up.id));
          path.insert(0, up.id);
        }
        final at = start.copyWith(floor: node.depth, path: path, coins: 999);
        if (descentStopOf(at)?.event != DescentEvent.pool) continue;
        final struck = descentChooseStop(at, data, 1);
        if (towerStoreKindOf(struck) != TowerEventKind.bargain) continue;
        met['descent fire bargain'] = struck;
        break;
      }
    }
    return met;
  }();

  Future<void> open(WidgetTester tester, TowerRun run, String lang) async {
    mockTts();
    SharedPreferences.setMockInitialValues({
      towerRunPrefsKey: jsonEncode(run.toJson()),
      'app_language': lang,
      'tutorial_enabled': false,
      'tower_inventory_hint_seen': true,
      'tower_arrival_seen': '${run.seed}:${run.floor}',
    });
    usePhone(tester, const Size(384, 832));
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(ProviderScope(
        key: UniqueKey(),
        child: const MediaQuery(
            data: MediaQueryData(size: Size(384, 832), disableAnimations: true),
            child: MaterialApp(home: TowerFloorScreen()))));
    await settleRounds(tester, rounds: 24, realMs: 20);
    // A merchant met by the bonfire: a tap on him opens his stall.
    final figure = find.byKey(const Key('tower_merchant_figure'));
    if (figure.evaluate().isNotEmpty) {
      await tester.tap(figure);
      await settleRounds(tester, rounds: 8, realMs: 20);
    }
  }

  List<String> rawKeys() => {
        for (final e in find.byType(RichText).evaluate())
          for (final m
              in _rawKey.allMatches((e.widget as RichText).text.toPlainText()))
            m[0]!,
      }.toList();

  /// Every element whose key starts with [stem].
  List<String> keysOf(String stem) => {
        for (final e in find
            .byWidgetPredicate((w) =>
                w.key is ValueKey<String> &&
                (w.key as ValueKey<String>).value.startsWith(stem))
            .evaluate())
          (e.widget.key as ValueKey<String>).value,
      }.toList();

  test('the stores the guard walks: every keeper, both ways', () {
    expect(
        stores.keys,
        containsAll([
          'tower market bearded',
          'tower fire bearded',
          'tower fire hooded',
          'tower fire skillSeller',
          'tower fire diceSeller',
          'tower fire relicSeller',
          'tower fire bargain',
          'descent fire bearded',
          'descent fire skillSeller',
          'descent fire diceSeller',
          'descent fire relicSeller',
          'descent fire bargain',
        ]));
  });

  testWidgets('every ware has its words, in French and in English',
      (tester) async {
    final wrong = <String>[];
    for (final MapEntry(key: name, value: run) in stores.entries) {
      for (final lang in ['fr', 'en']) {
        await open(tester, run, lang);
        void read(String where) => wrong
            .addAll([for (final k in rawKeys()) '$name ($lang) $where: $k']);
        read('page');
        // Every good's own card, and every keeper of a Market.
        for (final key in [
          ...keysOf('tower_good_'),
          ...keysOf('tower_market_sheet_'),
        ]) {
          final f = find.byKey(Key(key));
          if (f.evaluate().isEmpty) continue;
          await tester.ensureVisible(f.first);
          await tester.tap(f.first, warnIfMissed: false);
          await settleRounds(tester, rounds: 5, realMs: 15);
          read(key);
          await tester.binding.handlePopRoute();
          await settleRounds(tester, rounds: 5, realMs: 15);
          if (find.byKey(Key(key)).evaluate().isEmpty) {
            await open(tester, run, lang);
          }
        }
        // As many wares on the page as the stall has.
        final stock = [...?towerEventOf(run, data)?.stock].map((s) => s.id);
        if (name.contains('fire') && !name.contains('bargain')) {
          for (final id in stock) {
            if (find.byKey(Key('tower_good_$id')).evaluate().isEmpty &&
                find.byKey(Key('tower_stall_$id')).evaluate().isEmpty) {
              wrong.add('$name ($lang): no ware $id on the page');
            }
          }
        }
      }
    }
    expect(wrong, isEmpty);
  }, timeout: const Timeout(Duration(minutes: 5)));

  testWidgets('a ware that deals cards shows them, with no way out but a card',
      (tester) async {
    final wrong = <String>[];
    final choices = <String>{};
    for (final MapEntry(key: name, value: run) in stores.entries) {
      for (final ware in {
        for (final s in [...?towerEventOf(run, data)?.stock]) s.id,
        towerStallBoonId,
      }) {
        final bought = towerBuy(run, data, ware, hero: towerHeroOf(run, data));
        if (bought.stallOffer.isEmpty) continue;
        choices.add('$name $ware');
        await open(tester, bought, 'fr');
        final cards = [
          for (var i = 0; i < bought.stallOffer.length; i++)
            if (find.byKey(Key('tower_card_$i')).evaluate().isEmpty) i
        ];
        if (cards.isNotEmpty) wrong.add('$name $ware: no card $cards');
        for (final leave in ['tower_merchant_leave', 'tower_market_leave']) {
          if (find.byKey(Key(leave)).hitTestable().evaluate().isNotEmpty) {
            wrong.add('$name $ware: $leave can be tapped');
          }
        }
      }
    }
    expect(wrong, isEmpty);
    expect(
        choices,
        containsAll([
          'tower market bearded boon',
          'tower fire bearded boon',
          'tower fire skillSeller skill_rank',
          'tower fire skillSeller skill_fresh',
          'tower fire diceSeller dice_clan',
          'descent fire bearded boon',
          'descent fire skillSeller skill_rank',
          'descent fire skillSeller skill_fresh',
          'descent fire diceSeller dice_clan',
        ]));
  }, timeout: const Timeout(Duration(minutes: 5)));
}
