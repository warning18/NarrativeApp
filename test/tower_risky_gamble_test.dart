// The riskier gamble (tower_rules4.dart's towerRiskyGamble*, the user's
// answer to Core's deep review, 3 December 2026): a trial switch, off by
// default, taken by a climb as it begins and saved with it; with it on,
// about a third of the gambles taken go bad (the bot: 37%, against 22%).
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_rules4.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/providers/combat_settings_provider.dart';
import 'package:narrative_data_app/screens/settings_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_providers.dart';

import 'support/pump.dart';
import 'support/tower_data.dart';

const _bad = {
  TowerGambleOutcome.dud,
  TowerGambleOutcome.wound,
  TowerGambleOutcome.spill,
  TowerGambleOutcome.hex,
};

double _badShare(Map<TowerGambleOutcome, int> weights) {
  final total = weights.values.fold<int>(0, (n, w) => n + w);
  final bad = [
    for (final e in weights.entries)
      if (_bad.contains(e.key)) e.value
  ].fold<int>(0, (n, w) => n + w);
  return bad / total;
}

void main() {
  final data = towerDataFromAssets();
  tearDown(() => towerRiskyGambleOverride = null);

  TowerRun start() =>
      towerStart(seed: 5, raceId: 'human', professionId: 'warrior', data: data);

  test('off by default; the live weights are as before', () {
    expect(towerRiskyGambleLive, isFalse);
    expect(towerRiskyGambleOn, isFalse);
    final run = start();
    expect(run.riskyGamble, isFalse);
    expect(run.toJson().containsKey('riskyGamble'), isFalse);
    expect(towerGambleLootWeightsOf(run), same(towerGambleLootWeights));
    expect(towerGambleLevelUpWeightsOf(run), same(towerGambleLevelUpWeights));
    expect(_badShare(towerGambleLootWeights), closeTo(.30, 1e-9));
    expect(_badShare(towerGambleLevelUpWeights), closeTo(.35, 1e-9));
  });

  test('on: saved with the climb, the riskier weights dealt', () {
    towerRiskyGambleOverride = true;
    final run = start();
    expect(run.riskyGamble, isTrue);
    final back = TowerRun.fromJson(
        jsonDecode(jsonEncode(run.toJson())) as Map<String, dynamic>);
    expect(back.riskyGamble, isTrue);
    // Carried by every move.
    expect(back.copyWith(floor: 9).riskyGamble, isTrue);
    expect(towerGambleLootWeightsOf(back), same(towerRiskyGambleLootWeights));
    expect(_badShare(towerRiskyGambleLootWeights), closeTo(.48, 1e-9));
    expect(_badShare(towerRiskyGambleLevelUpWeights), closeTo(.52, 1e-9));
  });

  test('the cards dealt follow the climb, not the switch now', () {
    var badRisky = 0, badLive = 0, dealt = 0;
    for (var seed = 1; seed <= 3000; seed++) {
      final live = towerStart(
              seed: seed, raceId: 'human', professionId: 'warrior', data: data)
          .copyWith(floor: 1 + seed % 29);
      final risky = live.copyWith(riskyGamble: true);
      const cards = [
        TowerReward(TowerRewardKind.skill, id: 'a'),
        TowerReward(TowerRewardKind.skill, id: 'b'),
        TowerReward(TowerRewardKind.skill, id: 'c'),
      ];
      final a = towerDealRoundTwo(live, cards, TowerTableKind.loot).outcome;
      final b = towerDealRoundTwo(risky, cards, TowerTableKind.loot).outcome;
      // The same tables get a gamble card either way; only its outcome moves.
      expect(a == null, b == null, reason: 'seed $seed');
      if (a == null) continue;
      dealt++;
      if (_bad.contains(a)) badLive++;
      if (_bad.contains(b)) badRisky++;
    }
    expect(dealt, greaterThan(300));
    expect(badLive / dealt, closeTo(.30, .06));
    expect(badRisky / dealt, closeTo(.48, .06));
  });

  test('a climb begun takes the setting as it is', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    for (final setting in [false, true]) {
      SharedPreferences.setMockInitialValues({});
      final container = ProviderContainer();
      addTearDown(container.dispose);
      await container
          .read(towerRiskyGambleProvider.notifier)
          .setEnabled(setting);
      final run = await container
          .read(towerProvider.notifier)
          .start(data: data, raceId: 'human', professionId: 'warrior', seed: 9);
      expect(run.riskyGamble, setting);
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
    final row = find.byKey(const Key('tower_risky_gamble_setting'));
    await tester.scrollUntilVisible(row, 200,
        scrollable: find.byType(Scrollable).first);
    expect(container.read(towerRiskyGambleProvider), isFalse);
    await tester.tap(row);
    await tester.pump();
    expect(container.read(towerRiskyGambleProvider), isTrue);
  });
}
