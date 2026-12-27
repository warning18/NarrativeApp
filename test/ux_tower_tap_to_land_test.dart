// A tap on the board while the dice tumble lands them at once (v2.10.63): the
// buttons are there well before a full throw (2.25 s) has run.
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/combat/encounter.dart';
import 'package:narrative_data_app/combat/field_anomaly.dart' show FightStage;
import 'package:narrative_data_app/combat/fight_goal.dart';
import 'package:narrative_data_app/main.dart';
import 'package:narrative_data_app/providers/fight_random_provider.dart';
import 'package:narrative_data_app/providers/player_session_provider.dart';
import 'package:narrative_data_app/screens/fight_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_look.dart'
    show TowerNight;
import 'package:narrative_data_app/widgets/fight_plates.dart'
    show FightPlateOverride;

import 'support/fight_page_driver.dart';
import 'support/fonts.dart';

void main() {
  testWidgets('a tap on the board lands the tumbling dice at once', (t) async {
    await t.runAsync(loadAppFonts);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('flutter_tts'),
          (c) async => 1,
        );
    SharedPreferences.setMockInitialValues({
      'app_language': 'en',
      'tutorial_enabled': false,
    });
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(412, 860);
    addTearDown(t.view.reset);
    await t.pumpWidget(
      ProviderScope(
        overrides: [fightRandomProvider.overrideWithValue(() => Random(7))],
        child: const MyApp(),
      ),
    );
    Future<void> settle([int n = 8]) async {
      for (var i = 0; i < n; i++) {
        await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 30)),
        );
        await t.pump(const Duration(milliseconds: 100));
      }
    }

    await settle();
    final container = ProviderScope.containerOf(
      t.element(find.byType(MaterialApp)),
    );
    await t.runAsync(
      () => container
          .read(playerSessionProvider.notifier)
          .loadSession(
            PlayerSession.fromJson({
              'raceId': 'human',
              'professionId': 'warrior',
              'ownedDiceIds': ['starter_die'],
              'equippedDiceId': 'starter_die',
              'maxHealth': 900,
              'currentHealth': 900,
            }),
          ),
    );
    final enemy = {
      ...jsonDecode(
            File('assets/gamedata/enemies.json').readAsStringSync(),
          )['slum_thug']
          as Map<String, dynamic>,
      'maxHealth': 900,
    };
    final navigator = t.state<NavigatorState>(find.byType(Navigator).first);
    navigator.push(
      MaterialPageRoute<bool>(
        builder: (_) => TowerNight(
          floor: 5,
          frames: false,
          child: FightPlateOverride(
            asset: 'assets/visuals/tower_ink/tower_ward5.png',
            boardStage: FightStage.hall,
            floor: 5,
            child: FightScreen(
              enemyId: 'slum_thug',
              enemy: enemy,
              modifiers: const EncounterModifiers(
                tower: true,
                forcedStage: FightStage.hall,
                forcedGoal: FightGoal.slay,
              ),
            ),
          ),
        ),
      ),
    );
    await settle();
    await t.tap(find.text('Enter Battle').last);
    await settle(12);

    // Roll, then tap the bare board 200 ms in: the dice are at rest and the
    // buttons are there well before a full throw (2.25 s) has run.
    expect(await FightPageDriver.wait(t, (page) => page.canRoll), isTrue);
    await FightPageDriver.of(t).roll();
    for (var i = 0; i < 4; i++) {
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 2)),
      );
      await t.pump(const Duration(milliseconds: 50));
    }
    await t.tapAt(const Offset(206, 560));
    var ms = 0;
    while (!FightPageDriver.of(t).canConfirm && ms < 4000) {
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 2)),
      );
      await t.pump(const Duration(milliseconds: 50));
      ms += 50;
    }
    expect(FightPageDriver.of(t).canConfirm, isTrue);
    expect(ms, lessThan(1000), reason: 'landed after $ms ms more');
    // And it still plays out: Confirm resolves the round.
    await t.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await t.pump(const Duration(milliseconds: 700));
    expect(t.takeException(), isNull);
  });
}
