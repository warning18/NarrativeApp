// The Tower's pre-fight screen (UX-2): the doctrine and the ground are
// one-line chips (a tap reads the rule), the mana note is behind an info icon;
// a fight outside the Tower keeps its banners.
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/combat/battlefield_condition.dart';
import 'package:narrative_data_app/combat/encounter.dart';
import 'package:narrative_data_app/combat/fight_goal.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/main.dart';
import 'package:narrative_data_app/providers/fight_random_provider.dart';
import 'package:narrative_data_app/providers/player_session_provider.dart';
import 'package:narrative_data_app/screens/fight/fight_tips.dart';
import 'package:narrative_data_app/screens/fight_screen.dart';

import 'support/mocks.dart';
import 'support/pump.dart';

Map<String, dynamic> _enemy(String id) {
  final all = jsonDecode(
    File('assets/gamedata/enemies.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  return {...(all[id] as Map<String, dynamic>), 'enemyId': id};
}

void main() {
  testWidgets('the Tower pre-fight: rules as chips, mana note behind an icon', (
    tester,
  ) async {
    mockTts();
    SharedPreferences.setMockInitialValues({});
    usePhone(tester, const Size(360, 780));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [fightRandomProvider.overrideWithValue(() => Random(7))],
        child: const MyApp(),
      ),
    );
    await settleApp(tester);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    );
    await tester.runAsync(
      () => container
          .read(appLanguageProvider.notifier)
          .setLanguage(AppLanguage.en),
    );
    await tester.runAsync(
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
    NavigatorState navigator() =>
        tester.state<NavigatorState>(find.byType(Navigator).first);
    Future<void> push(bool tower) async {
      navigator().push(
        MaterialPageRoute<bool>(
          builder: (_) => FightScreen(
            enemyId: 'slum_thug',
            enemy: _enemy('slum_thug'),
            modifiers: EncounterModifiers(
              tower: tower,
              forcedGoal: FightGoal.slay,
              forcedCondition: BattlefieldCondition.highGround,
            ),
          ),
        ),
      );
      await settleApp(tester);
    }

    // The Tower: two chips, no banner, the rule's words only once a chip is
    // tapped; the mana note only once its icon is.
    await push(true);
    expect(find.byKey(const Key('fight_setup_rules')), findsOneWidget);
    expect(find.byKey(const Key('fight_setup_rule_doctrine')), findsOneWidget);
    expect(find.byKey(const Key('fight_setup_rule_ground')), findsOneWidget);
    expect(find.byKey(const Key('fight_doctrine_banner')), findsNothing);
    expect(find.textContaining('Each hit they land'), findsNothing);
    await tester.tap(find.byKey(const Key('fight_setup_rule_doctrine')));
    await tester.pump();
    expect(
      find.byKey(const Key('fight_setup_rule_text_doctrine')),
      findsOneWidget,
    );
    expect(find.textContaining('Each hit they land'), findsOneWidget);
    await tester.tap(find.byKey(const Key('fight_setup_rule_doctrine')));
    await tester.pump();
    expect(
      find.byKey(const Key('fight_setup_rule_text_doctrine')),
      findsNothing,
    );
    expect(find.byKey(const Key('fight_setup_mana_note')), findsNothing);
    await tester.tap(find.byKey(const Key('fight_setup_mana_info')));
    await tester.pump();
    expect(find.byKey(const Key('fight_setup_mana_note')), findsOneWidget);
    expect(find.text('Enter Battle'), findsOneWidget);
    // The story's tips and loadout chips stay out of the Tower (#1402).
    expect(find.byType(FightTipsCard), findsNothing);
    navigator().pop();
    await settleApp(tester);

    // Any other fight keeps its banners.
    await push(false);
    expect(find.byKey(const Key('fight_setup_rules')), findsNothing);
    expect(find.byKey(const Key('fight_doctrine_banner')), findsOneWidget);
    expect(find.byKey(const Key('fight_setup_mana')), findsNothing);
    expect(find.byType(FightTipsCard), findsOneWidget);
  });
}
