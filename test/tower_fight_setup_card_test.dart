// The page before a fight: "(scaled to level N)" means nothing in the Tower,
// whose foes follow the floor (#1863); the story's page keeps it.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/combat/encounter.dart';
import 'package:narrative_data_app/main.dart';
import 'package:narrative_data_app/providers/player_session_provider.dart';
import 'package:narrative_data_app/screens/fight_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_look.dart'
    show TowerNight;

import 'dec_fight_harness.dart' show sturdyFoe;
import 'skill_fight_harness.dart' show pumpUntil, settle, shows;
import 'support/bundle.dart';
import 'support/mocks.dart';
import 'support/pump.dart';

void main() {
  freshBundlePerTest();
  for (final tower in [true, false]) {
    testWidgets(
      tower
          ? 'the Tower\'s foe card names no level'
          : 'the story\'s foe card keeps its level',
      (tester) async {
        mockTts();
        SharedPreferences.setMockInitialValues({});
        usePhone(tester, const Size(600, 1600));
        await tester.pumpWidget(
          ProviderScope(key: UniqueKey(), child: const MyApp()),
        );
        await settle(tester);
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
                  'ownedDiceIds': ['warrior_starter_die'],
                  'equippedDiceId': 'warrior_starter_die',
                }),
              ),
        );
        final fight = FightScreen(
          enemyId: 'slum_thug',
          enemy: sturdyFoe(),
          modifiers: EncounterModifiers(tower: tower, calmOpening: true),
        );
        tester
            .state<NavigatorState>(find.byType(Navigator).first)
            .push(
              MaterialPageRoute<bool>(
                builder: (_) => tower
                    ? TowerNight(
                        floor: 5,
                        frames: false,
                        sky: true,
                        drift: false,
                        child: fight,
                      )
                    : fight,
              ),
            );
        await pumpUntil(tester, () => shows('Enter Battle'));
        expect(
          find.byKey(const Key('fight_setup_foe_0')),
          tower ? findsOneWidget : findsNothing,
        );
        expect(
          find.textContaining('scaled to level'),
          tower ? findsNothing : findsOneWidget,
        );
        // Its health is still told.
        expect(find.textContaining(RegExp(r'\d{3,}')), findsWidgets);
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 3));
      },
    );
  }
}
