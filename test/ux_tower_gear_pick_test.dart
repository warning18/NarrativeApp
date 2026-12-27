// The gear swap step keeps its name (tower_gear_pick_<floor>) and opens
// whole over the page, its tags behind it (the tabs' PR, 2.10.480).
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/screens/tower/tower_discovery.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';

import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_screens_152.dart';

void main() {
  setUp(() => towerDiscoveryOn = false);
  TowerRun replace() {
    final r = climb152(1).copyWith(
      floor: 4,
      taken: {
        1: const TowerReward(TowerRewardKind.gear, id: 'bloodthorn_blade'),
      },
      gearKept: {1: true},
    );
    return r.copyWith(
      health: towerHeroOf(r, data152).maxHealth - 5,
      status: TowerStatus.choosing,
      table: TowerTableKind.loot,
      offer: const [
        TowerReward(TowerRewardKind.gear, id: 'siphon_wand'),
        TowerReward(TowerRewardKind.purse, amount: 2),
      ],
    );
  }

  testWidgets('the gear swap step stands over the tags, whole', (tester) async {
    await tester.runAsync(loadAppFonts);
    mockTts();
    final run = replace();
    SharedPreferences.setMockInitialValues({
      'tutorial_enabled': false,
      'app_language': 'fr',
      ...runPrefs152(run),
      'tower_run_v1': jsonEncode(run.toJson()),
    });
    usePhone(tester, const Size(360, 640));
    final c = ProviderContainer();
    addTearDown(c.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: const MaterialApp(home: TowerFloorScreen()),
      ),
    );
    await settleRounds(tester, rounds: 30, realMs: 30);
    await tester.tap(
      find.byKey(const Key('tower_card_0')),
      warnIfMissed: false,
    );
    await settleRounds(tester, rounds: 10, realMs: 30);
    await tester.fling(
      find.byKey(const Key('tower_card_0')),
      const Offset(0, -260),
      1500,
      warnIfMissed: false,
    );
    await settleRounds(tester, rounds: 16, realMs: 30);
    // The swap question, a step of its own (tower_gear_pick_<floor>), on the
    // page; the tags stay behind it.
    final pick = find.byKey(ValueKey('tower_gear_pick_${run.floor}'));
    expect(pick, findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 3));
  });
}
