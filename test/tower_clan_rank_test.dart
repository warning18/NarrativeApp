// Clan rank (tower_clan_rank.dart; the user's go of 4 December 2026): the
// clans' favour gives ranks; rank 2 a +1 on the clan's parley, rank 3 its
// Bargain one cost step lower, rank 4 a start sworn to it. A trial, off by
// default; a climb keeps the ranks it began with.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_bargains.dart';
import 'package:narrative_data_app/data/tower/tower_clan_rank.dart';
import 'package:narrative_data_app/data/tower/tower_fresh.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/l10n/app_strings.dart';
import 'package:narrative_data_app/providers/combat_settings_provider.dart';
import 'package:narrative_data_app/screens/settings_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_providers.dart';

import 'support/pump.dart';
import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();
  tearDown(() => towerClanRankOverride = null);

  TowerRun start({Map<String, int> favour = const {}}) => towerStart(
      seed: 4,
      raceId: 'human',
      professionId: 'warrior',
      favour: favour,
      data: data);

  test('off by default; the ranks of a favour', () {
    expect(towerClanRankOn, isFalse);
    expect(towerClanRankOf(0), 0);
    expect(towerClanRankOf(9), 0);
    expect(towerClanRankOf(10), 1);
    expect(towerClanRankOf(60), 3);
    expect(towerClanRankOf(999), 5);
    expect(towerClanToNextOf(25), 5);
    expect(towerClanToNextOf(160), isNull);
    final plain = start(favour: {'mire': 200});
    expect(plain.clanRank, isFalse);
    expect(plain.clanRanks, isEmpty);
    expect(plain.toJson().containsKey('clanRanks'), isFalse);
  });

  test('a climb keeps the ranks it began with, saved', () {
    towerClanRankOverride = true;
    final run = start(favour: {'mire': 65, 'vigil': 5, 'crows': 100});
    expect(run.clanRank, isTrue);
    expect(run.clanRanks, {'mire': 3, 'crows': 4});
    final back = TowerRun.fromJson(
        jsonDecode(jsonEncode(run.toJson())) as Map<String, dynamic>);
    expect(back.clanRanks, run.clanRanks);
    expect(back.clanRank, isTrue);
  });

  test('rank 2: +1 against the clan\'s parley guardian', () {
    final run = start().copyWith(clanRanks: {'mire': 2, 'vigil': 1});
    expect(towerClanParleyEdgeOf(run, 'mire'), towerClanParleyEdge);
    expect(towerClanParleyEdgeOf(run, 'vigil'), 0);
    expect(towerClanParleyEdgeOf(run, 'crows'), 0);
  });

  test('rank 3: the clan\'s Bargain one cost step lower', () {
    final ranked = start().copyWith(
        clanRanks: {'dominion': 3, 'crows': 3, 'penitents': 3, 'compact': 3});
    final plain = start();
    int cost(TowerRun run, TowerBargainDeal deal, int n) =>
        towerClanBargainCostOf(run, deal, n);
    // A quarter less, at least one.
    expect(cost(ranked, TowerBargainDeal.tally, 12), 9);
    expect(cost(ranked, TowerBargainDeal.tally, 3), 2);
    // A blood cut stays one or more (0 reads as refused).
    expect(cost(ranked, TowerBargainDeal.tally, 1), 1);
    expect(cost(ranked, TowerBargainDeal.broker, 8), 6);
    expect(cost(ranked, TowerBargainDeal.ember, 10), 8);
    expect(cost(ranked, TowerBargainDeal.smith, 1), 0);
    // No clan (the Croupier), the Courtier's Hex, no rank: as they are.
    expect(cost(ranked, TowerBargainDeal.croupier, 1), 1);
    expect(cost(ranked, TowerBargainDeal.courtier, 0), 0);
    for (final deal in TowerBargainDeal.values) {
      expect(cost(plain, deal, 12), 12, reason: deal.name);
    }
    // Rank 2 is not enough.
    expect(
        cost(start().copyWith(clanRanks: {'dominion': 2}),
            TowerBargainDeal.tally, 12),
        12);
  });

  test('rank 3 with the Compact: the Smith takes nothing, gives as ever', () {
    const floor = 14;
    final base = start().copyWith(
        floor: floor + 1,
        store: floor,
        freshBargains: true,
        bargainDeals: {floor: TowerBargainDeal.smith.name});
    final hero = towerHeroOf(base, data);
    final faces = towerSmithDealFacesOf(hero)!;
    final before = hero.ownedDice[faces.die]!;
    for (final (rank, loss) in [(0, towerSmithDealLoss), (3, 0)]) {
      final run = base.copyWith(clanRanks: {if (rank > 0) 'compact': rank});
      final took =
          towerTakeFreshBargain(run, data, floor, TowerBargainDeal.smith, true);
      expect(took.bargainDeals[floor], endsWith(':$loss'));
      final after = towerHeroOf(took, data).ownedDice[faces.die]!;
      expect(after[faces.weak]['value'],
          (before[faces.weak]['value'] as num) - loss,
          reason: 'rank $rank');
      expect(after[faces.best]['value'],
          (before[faces.best]['value'] as num) + towerSmithDealGain);
    }
    // A record from before (four parts): the usual loss.
    final old = base.copyWith(bargainTaken: {
      floor
    }, bargainDeals: {
      floor: 'smith:${faces.die}:${faces.weak}:${faces.best}',
    });
    expect(towerHeroOf(old, data).ownedDice[faces.die]![faces.weak]['value'],
        (before[faces.weak]['value'] as num) - towerSmithDealLoss);
  });

  test('rank 4: the clans a climb may start sworn to', () {
    expect(
        towerClanStartOathsOf({'mire': 4, 'vigil': 5, 'dominion': 3},
            pool: towerStartClans),
        ['mire']);
    expect(towerClanStartOathsOf({'mire': 4, 'vigil': 5}), ['vigil', 'mire']);
    expect(towerClanStartOathsOf(const {}), isEmpty);
  });

  test('the controller starts sworn only when rank 4 opens it', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    for (final (on, favour, sworn) in [
      (true, 100, 'mire'),
      (true, 99, ''),
      (false, 160, ''),
    ]) {
      SharedPreferences.resetStatic();
      SharedPreferences.setMockInitialValues({
        towerMarksPrefsKey:
            jsonEncode(TowerProgress(favour: {'mire': favour}).toJson()),
        'tower_clan_rank': on,
      });
      final container = ProviderContainer();
      addTearDown(container.dispose);
      await container.read(towerClanRankProvider.notifier).loaded;
      final run = await container.read(towerProvider.notifier).start(
          data: data,
          raceId: 'human',
          professionId: 'warrior',
          seed: 9,
          sworn: 'mire');
      expect(run.mainClanId, sworn, reason: 'on $on favour $favour');
      expect(run.clanRank, on);
      expect(run.clanRanks['mire'] ?? 0, on ? towerClanRankOf(favour) : 0);
    }
  });

  test('the words: the Settings row and Narrative\'s ranks', () {
    for (final key in [
      'tower_clan_rank_setting_title',
      'tower_clan_rank_setting_desc',
      for (var r = 1; r <= towerClanRanks.length; r++) 'tower_clan_rank_$r',
    ]) {
      expect(hasStringKey(key), isTrue, reason: key);
    }
  });

  testWidgets('the Settings row turns the trial on', (tester) async {
    SharedPreferences.setMockInitialValues({});
    usePhone(tester, const Size(412, 860));
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: SettingsScreen())));
    await tester.pump();
    final row = find.byKey(const Key('tower_clan_rank_setting'));
    await tester.scrollUntilVisible(row, 200,
        scrollable: find.byType(Scrollable).first);
    expect(container.read(towerClanRankProvider), isFalse);
    await tester.tap(row);
    await tester.pump();
    expect(container.read(towerClanRankProvider), isTrue);
  });
}
