// A rare merchant's stall in the Green Descent (v2.10.540): once descents
// began with their own rules (towerBeginRun) the skill, dice and relic
// sellers came down too, and the Descent's store page showed their wares as
// raw keys with the flask's icon. It now carries the Tower's own menu: its
// words, pictures and choices. The trader's stall stays as it was.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/descent_map.dart';
import 'package:narrative_data_app/data/tower/descent_stops.dart';
import 'package:narrative_data_app/data/tower/tower_descent.dart';
import 'package:narrative_data_app/data/tower/tower_events.dart';
import 'package:narrative_data_app/data/tower/tower_rare_cards.dart';
import 'package:narrative_data_app/data/tower/tower_rare_merchants.dart';
import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart'
    show TowerRewardKind;
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/providers/palette_provider.dart';
import 'package:narrative_data_app/screens/tower/tower_bonfire.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_merchant_keeper.dart';
import 'package:narrative_data_app/screens/tower/tower_providers.dart';
import 'package:narrative_data_app/data/tower/tower_coins.dart'
    show towerStallBoonId;
import 'package:narrative_data_app/theme/stitched_ink.dart';

import 'support/fonts.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();

  TowerRun on(int seed, DescentNode node) {
    final map = descentMapOf(seed);
    final path = <String>[node.id];
    var up = node;
    while (up.depth > 1) {
      up = map.nodes.values
          .firstWhere((p) => p.depth == up.depth - 1 && p.next.contains(up.id));
      path.insert(0, up.id);
    }
    final start = descentStart(
        seed: seed, raceId: 'human', professionId: 'warrior', data: data);
    return start.copyWith(
        floor: node.depth,
        path: path,
        status: TowerStatus.climbing,
        coins: 999);
  }

  /// A descent at a trader's stop kept by [keeper] (null: the trader
  /// himself): before "Approcher", and with the store open at the fire.
  ({TowerRun before, TowerRun open}) stopOf(TowerRareKeeper? keeper) {
    for (var seed = 1; seed < 400; seed++) {
      for (final n in descentMapOf(seed).nodes.values) {
        if (descentStopKindOf(n) != DescentStopKind.shop) continue;
        final before = on(seed, n);
        final run = descentChooseStop(before, data, 0);
        if (!descentStoreWaiting(run) ||
            towerStoreKindOf(run) != TowerEventKind.merchant) {
          continue;
        }
        if (towerRareKeeperAt(run, run.store!) == keeper) {
          return (before: before, open: run);
        }
      }
    }
    throw StateError('no stall of $keeper');
  }

  TowerRun stallOf(TowerRareKeeper? keeper) => stopOf(keeper).open;

  /// The Tower's screen on the run saved now (a resume), in [lang].
  Future<ProviderContainer> open(WidgetTester tester,
      {String lang = 'en'}) async {
    usePhone(tester, const Size(360, 740));
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await container
        .read(appLanguageProvider.notifier)
        .setLanguage(lang == 'fr' ? AppLanguage.fr : AppLanguage.en);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: buildAppTheme(
            container.read(appPaletteProvider).schemeFor(Brightness.light)),
        home: const TowerFloorScreen(),
      ),
    ));
    await settleRounds(tester, rounds: 24, realMs: 30);
    return container;
  }

  Future<ProviderContainer> pump(WidgetTester tester, TowerRun run,
      {String lang = 'en'}) {
    SharedPreferences.setMockInitialValues({
      'app_language': lang,
      'tower_run_v1': jsonEncode(run.toJson()),
      'tutorial_enabled': false,
    });
    return open(tester, lang: lang);
  }

  // One test: the Tower's save keeps a run across tests otherwise.
  testWidgets('rare merchants at a Descent fire: words, pictures, every ware',
      (tester) async {
    await tester.runAsync(loadAppFonts);
    // The bonfire scene, off in tests by default (flutter_test_config).
    final was = towerBonfireOn;
    towerBonfireOn = true;
    addTearDown(() => towerBonfireOn = was);
    for (final keeper in TowerRareKeeper.values) {
      for (final lang in ['fr', 'en']) {
        final run = stallOf(keeper);
        await pump(tester, run, lang: lang);
        final where = '${keeper.name} ($lang)';
        expect(find.byKey(const Key('tower_store_menu')), findsOneWidget,
            reason: where);
        expect(
            find.byKey(Key('tower_npc_${switch (keeper) {
              TowerRareKeeper.skills => 'skillSeller',
              TowerRareKeeper.dice => 'diceSeller',
              TowerRareKeeper.relics => 'relicSeller',
            }}')),
            findsOneWidget,
            reason: '$where: his own figure');
        // By the fire, the merchant himself, standing (his sheet is a
        // standing one), as on the Tower's page.
        final stage =
            tester.widget<TowerBonfireStage>(find.byType(TowerBonfireStage));
        final rest = towerKeeperRest(towerMerchantKeeperOf(run));
        expect(stage.guest, rest.sheet, reason: '$where: his sheet');
        expect(stage.guestStands, isTrue, reason: '$where: he stands');
        for (final ware in towerRareWaresOf(keeper)) {
          expect(find.byKey(Key('tower_good_${towerRareWareId(ware)}')),
              findsOneWidget,
              reason: '$where: ${towerRareWareId(ware)} listed');
        }
        // No raw key anywhere on the page, no trader's flask rows.
        final raw = find.byWidgetPredicate((w) =>
            w is Text &&
            RegExp(r'\b(tower|descent)_[a-z_]+\b').hasMatch(w.data ?? ''));
        expect(raw, findsNothing, reason: '$where: raw keys');
        expect(find.byIcon(Icons.local_drink_outlined), findsNothing,
            reason: where);
      }
    }
    // Every ware bought once, the choices taken, sold stays sold.
    for (final keeper in TowerRareKeeper.values) {
      var run = stallOf(keeper).copyWith(health: 5);
      // Both halves of a merge held, so the fuse is on sale.
      if (keeper == TowerRareKeeper.skills) {
        final recipe = [
          for (final id in data.merges.keys.toList()..sort())
            if (towerFuseRecipeOf(id, data, merge: run.mergeRules)
                case final r?)
              r
        ].first;
        run = run.copyWith(levelUps: {
          1: [
            for (final s in recipe.inputs)
              TowerReward(TowerRewardKind.skill, id: s)
          ],
        });
      }
      var container = await pump(tester, run);
      final store = run.store!;
      TowerRun now() => container.read(towerProvider).value!.run!;
      Future<void> tapKey(Key key) async {
        await tester.ensureVisible(find.byKey(key));
        await tester.tap(find.byKey(key));
        await settleRounds(tester, rounds: 12, realMs: 20);
      }

      for (final ware in towerRareWaresOf(keeper)) {
        final id = towerRareWareId(ware);
        final coins = now().coins;
        final price = towerRarePriceOf(ware);
        await tapKey(Key('tower_good_$id'));
        if (ware == TowerStockKind.trueCut) {
          // The true cut: a die, then a face.
          await tapKey(const Key('tower_smith_die_0'));
          final face = find.byWidgetPredicate((w) =>
              w.key is ValueKey<String> &&
              (w.key! as ValueKey<String>)
                  .value
                  .startsWith('tower_smith_face_'));
          await tester.tap(face.first);
          await settleRounds(tester, rounds: 12, realMs: 20);
        } else {
          await tapKey(const Key('tower_good_buy'));
        }
        expect(now().coins, coins - price, reason: '$id paid once');
        expect(now().bought[store], contains(id), reason: '$id sold');
        if (now().stallOffer.isNotEmpty) {
          // A choice: the Tower's table of cards.
          expect(
              find.byKey(const Key('tower_stall_boon_table')), findsOneWidget,
              reason: '$id: its cards');
          // Saved and resumed in the middle: the same cards wait.
          final offer = now().stallOffer;
          container = await open(tester);
          expect(now().stallOffer, offer);
          expect(
              find.byKey(const Key('tower_stall_boon_table')), findsOneWidget,
              reason: '$id: its cards after a resume');
          await container.read(towerProvider.notifier).takeStallBoon(0);
          await settleRounds(tester, rounds: 12, realMs: 20);
          expect(now().stallOffer, isEmpty);
          expect(find.byKey(const Key('tower_store_menu')), findsOneWidget,
              reason: '$id: back to the stall');
          expect(now().coins, coins - price, reason: '$id: paid once');
        }
      }
      // Sold wares stay sold, also after a resume; a second Buy takes no
      // coin.
      container = await open(tester);
      for (final ware in towerRareWaresOf(keeper)) {
        expect(now().bought[store], contains(towerRareWareId(ware)));
      }
      final coins = now().coins;
      final first = towerRareWareId(towerRareWaresOf(keeper).first);
      await tapKey(Key('tower_good_$first'));
      if (find.byKey(const Key('tower_good_buy')).evaluate().isNotEmpty) {
        await tester.tap(find.byKey(const Key('tower_good_buy')),
            warnIfMissed: false);
        await settleRounds(tester, rounds: 12, realMs: 20);
      }
      expect(now().coins, coins, reason: 'sold out: nothing taken');
      // Leaving closes the store; the way down is next.
      container = await open(tester);
      await tapKey(const Key('tower_merchant_leave'));
      expect(descentStoreWaiting(now()), isFalse, reason: 'left');
    }
    // The trader's stall in a Descent: the same menu; his favour (a boon,
    // a pick of three) opens its choice, also on a save resumed with it
    // paid and pending (a descent under way before this fix).
    final trader = stallOf(null);
    var container = await pump(tester, trader);
    TowerRun now() => container.read(towerProvider).value!.run!;
    expect(find.byKey(const Key('tower_store_menu')), findsOneWidget);
    expect(find.byKey(const Key('tower_npc_bearded')), findsOneWidget);
    final coins = now().coins;
    await tester
        .ensureVisible(find.byKey(const Key('tower_good_$towerStallBoonId')));
    await tester.tap(find.byKey(const Key('tower_good_$towerStallBoonId')));
    await settleRounds(tester, rounds: 12, realMs: 20);
    await tester.tap(find.byKey(const Key('tower_good_buy')));
    await settleRounds(tester, rounds: 12, realMs: 20);
    expect(now().stallOffer, isNotEmpty, reason: 'the favour dealt');
    expect(now().coins, lessThan(coins), reason: 'the favour paid');
    final paid = now().coins;
    expect(find.byKey(const Key('tower_stall_boon_table')), findsOneWidget,
        reason: "the favour's choice");
    container = await open(tester);
    expect(find.byKey(const Key('tower_stall_boon_table')), findsOneWidget,
        reason: 'the choice after a resume');
    await container.read(towerProvider.notifier).takeStallBoon(0);
    await settleRounds(tester, rounds: 12, realMs: 20);
    expect(now().stallOffer, isEmpty);
    expect(now().coins, paid, reason: 'paid once');
    expect(find.byKey(const Key('tower_store_menu')), findsOneWidget,
        reason: 'back to the stall');
    // A save from before this fix, the favour paid and its choice never
    // shown: it opens on the choice.
    final pending = towerBuy(trader, data, towerStallBoonId);
    expect(pending.stallOffer, isNotEmpty);
    container = await pump(tester, pending);
    expect(find.byKey(const Key('tower_stall_boon_table')), findsOneWidget,
        reason: 'a pending choice resumed');
  });

  test('the figure by the fire before "Approcher" is the one who sells', () {
    for (final keeper in [null, ...TowerRareKeeper.values]) {
      final stop = stopOf(keeper);
      expect(
          towerMerchantKeeperOf(stop.before), towerMerchantKeeperOf(stop.open),
          reason: keeper?.name ?? 'trader');
    }
  });
}
