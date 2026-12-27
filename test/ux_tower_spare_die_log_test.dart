// Rules 10's Spare die as the fight opens (R1, off in the app): its roll is
// told in the fight's log, named, before the player's first roll. English at
// 412 px, French at 360 px. Pictures with UX_SHOTS=<folder>.
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/combat/battlefield_condition.dart';
import 'package:narrative_data_app/combat/encounter.dart';
import 'package:narrative_data_app/combat/fight_goal.dart';
import 'package:narrative_data_app/main.dart';
import 'package:narrative_data_app/providers/fight_random_provider.dart';
import 'package:narrative_data_app/providers/player_session_provider.dart';
import 'package:narrative_data_app/screens/fight_screen.dart';

import 'fight_qa694_harness.dart' show loadApp;
import 'skill_fight_harness.dart' show gamedata, pumpUntil, settle, shows;
import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';

void main() {
  final shots = Platform.environment['UX_SHOTS'];

  // One test for every case (a second one in a file leaks the first's state).
  testWidgets('the spare die is named in the log as the fight opens', (
    tester,
  ) async {
    await tester.runAsync(loadAppFonts);
    mockTts();
    for (final (lang, width, height) in <(String, double, double)>[
      ('en', 412, 860),
      ('en', 360, 780),
    ]) {
      SharedPreferences.setMockInitialValues({
        'app_language': lang,
        'combat_dice_speed': 'quad',
        'gamedb_dice': jsonEncode({
          ...gamedata('dice.json'),
          'guard_die': {
            'diceName': 'guard_die',
            'numberOfFaces': 1,
            'faces': [
              {
                'faceName': 'Guard',
                'type': 'Defend',
                'value': 3,
                'element': 'None',
                'linkedSkillID': '',
              },
            ],
          },
        }),
      });
      usePhone(tester, Size(width, height));
      final key = GlobalKey();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [fightRandomProvider.overrideWithValue(() => Random(7))],
          child: RepaintBoundary(key: key, child: const MyApp()),
        ),
      );
      await loadApp(tester);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(MaterialApp)),
      );
      await tester.runAsync(
        () => container
            .read(playerSessionProvider.notifier)
            .loadSession(
              PlayerSession.fromJson({
                'raceId': 'human',
                'professionId': 'warrior',
                'ownedDiceIds': ['guard_die'],
                'equippedDiceId': 'guard_die',
                'maxHealth': 400,
                'currentHealth': 400,
              }),
            ),
      );
      final thug = {
        ...gamedata('enemies.json')['slum_thug'] as Map<String, dynamic>,
        'maxHealth': 900,
      };
      tester
          .state<NavigatorState>(find.byType(Navigator).first)
          .push(
            MaterialPageRoute<bool>(
              builder: (_) => FightScreen(
                enemyId: 'slum_thug',
                enemy: thug,
                modifiers: const EncounterModifiers(
                  forcedCondition: BattlefieldCondition.highGround,
                  forcedGoal: FightGoal.slay,
                  openingDieFaces: [
                    {
                      'faceName': 'Strike',
                      'type': 'Attack',
                      'value': 9,
                      'element': 'None',
                      'linkedSkillID': '',
                    },
                  ],
                ),
              ),
            ),
          );
      await loadApp(tester);
      await tester.tap(
        find.text(lang == 'en' ? 'Enter Battle' : 'Entrer au combat'),
      );
      await settle(tester);
      await pumpUntil(
        tester,
        () => shows(lang == 'en' ? 'Roll Dice' : 'Lancer les dés'),
      );
      expect(shows('Spare die: Attack'), isTrue, reason: 'the log names it');
      expect(tester.takeException(), isNull, reason: lang);
      if (shots != null) {
        Directory(shots).createSync(recursive: true);
        await tester.runAsync(() async {
          final b =
              key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          final image = await b.toImage(pixelRatio: 2);
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          File('$shots/spare-$lang-${width.toInt()}.png')
              .writeAsBytesSync(bytes!.buffer.asUint8List());
        });
      }
      await tester.pumpWidget(const SizedBox());
    }
  });
}
