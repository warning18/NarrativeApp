// Two Tower fights alive at once (a route stacked over another, a test that
// builds a second fight before the first is gone) each have their own panel
// keys: the fighter panels and the effects layer were three global keys, so
// the second fight threw "Multiple widgets used the same GlobalKey".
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

import 'support/fonts.dart';

void main() {
  testWidgets('two Tower fights in one tree build without a duplicate key', (
    t,
  ) async {
    await t.runAsync(loadAppFonts);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('flutter_tts'),
          (c) async => 1,
        );
    SharedPreferences.setMockInitialValues({'app_language': 'en'});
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
              'maxHealth': 400,
              'currentHealth': 400,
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
    for (var n = 0; n < 2; n++) {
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
    }
    expect(find.byType(FightScreen, skipOffstage: false), findsNWidgets(2));
    expect(t.takeException(), isNull);
  });
}
