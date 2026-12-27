// A setback (a floor's check) shows its sudden-event card first, like the other
// events: a tap on the card opens the check (QA's find on main, 7 December 2026).
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_gear_choice.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_pouch.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';

import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';
import 'support/tower_old_rules.dart';

void main() {
  // The same rules as the check flow's tests (rules of v2.10.200 off).
  towerPinRulesOff();
  final data = towerDataFromAssets();
  setUp(() => towerPouchOverride = false);
  tearDown(() => towerPouchOverride = null);

  testWidgets('the setback shows its card, a tap opens the check', (
    tester,
  ) async {
    await tester.runAsync(loadAppFonts);
    mockTts();
    final base = towerStart(
      seed: 2,
      raceId: 'human',
      professionId: 'warrior',
      events: towerEventsLive,
      rules: 4,
      data: data,
    ).copyWith(floor: 3);
    final hp = base.copyWith(health: towerHeroOf(base, data).maxHealth);
    var run = towerAfterFight(hp, data, won: true, healthLeft: hp.health);
    for (var i = 0; i < 6 && run.status == TowerStatus.choosing; i++) {
      if (run.checkPending) break;
      run = run.pendingGear != null
          ? towerDiscard(run, data)
          : towerPick(run, data, run.offer.isEmpty ? null : 0);
    }
    expect(run.checkPending, isTrue);
    SharedPreferences.setMockInitialValues({
      towerRunPrefsKey: jsonEncode(run.toJson()),
      'tutorial_enabled': false,
    });
    usePhone(tester, const Size(412, 860));
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: TowerFloorScreen())),
    );
    await settleRounds(tester, rounds: 30, realMs: 40);
    expect(
      find.byKey(const Key('tower_event_intro')),
      findsOneWidget,
      reason: 'the setback shows its card first',
    );
    expect(find.byKey(const Key('tower_event_modal')), findsNothing);
    await tester.tap(find.byKey(const Key('tower_event_intro')));
    await settleRounds(tester, rounds: 8, realMs: 30);
    expect(find.byKey(const Key('tower_event_intro')), findsNothing);
    expect(
      find.byKey(const Key('tower_event_modal')),
      findsOneWidget,
      reason: 'the tap opens the check',
    );
  });
}
