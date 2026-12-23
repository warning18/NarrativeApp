// Guard for the P3b rebuild (UX-2): a STORY fight keeps its own layout. The
// Tower's new header, scene and sheet sit behind the Tower gate; this pins the
// keys a story fight's battle screen shows, on a tall and on a short phone.
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/combat/encounter.dart';
import 'package:narrative_data_app/combat/field_anomaly.dart';
import 'package:narrative_data_app/combat/fight_goal.dart';
import 'package:narrative_data_app/main.dart';
import 'package:narrative_data_app/providers/fight_random_provider.dart';
import 'package:narrative_data_app/providers/player_session_provider.dart';
import 'package:narrative_data_app/screens/fight_screen.dart';
import 'support/pump.dart';
import 'support/mocks.dart';

Future<void> _settle(WidgetTester tester) =>
    settleRounds(tester, rounds: 8, realMs: 30);

Map<String, dynamic> _gamedata(String name) =>
    jsonDecode(File('assets/gamedata/$name').readAsStringSync())
        as Map<String, dynamic>;

Future<ProviderContainer> _start(
    WidgetTester tester, EncounterModifiers modifiers, Size size) async {
  mockTts();
  SharedPreferences.setMockInitialValues({});
  usePhone(tester, size);

  await tester.pumpWidget(ProviderScope(
      overrides: [fightRandomProvider.overrideWithValue(() => Random(7))],
      child: const MyApp()));
  await _settle(tester);
  final container =
      ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));
  await tester.runAsync(() => container
      .read(playerSessionProvider.notifier)
      .loadSession(PlayerSession.fromJson({
        'raceId': 'human',
        'professionId': 'warrior',
        'ownedDiceIds': ['starter_die'],
        'equippedDiceId': 'starter_die',
        'maxHealth': 400,
        'currentHealth': 400,
      })));
  // A thug that only braces, too sturdy to fall in a round or two.
  final thug = {
    ..._gamedata('enemies.json')['slum_thug'] as Map<String, dynamic>,
    'maxHealth': 900,
    'skillMoves': [
      {'skillID': 'brace', 'condition': 'Always', 'priority': 1},
    ],
  };
  final navigator = tester.state<NavigatorState>(find.byType(Navigator).first);
  navigator.push(MaterialPageRoute<bool>(
      builder: (_) => FightScreen(
          enemyId: 'slum_thug', enemy: thug, modifiers: modifiers)));
  await _settle(tester);
  return container;
}

void main() {
  testWidgets('a story fight keeps its layout keys, tall and short',
      (tester) async {
    for (final size in const [Size(600, 1600), Size(360, 640)]) {
      await _start(
          tester,
          const EncounterModifiers(
              forcedStage: FightStage.cliffs, forcedGoal: FightGoal.slay),
          size);
      for (var i = 0;
          i < 60 && find.text('Enter Battle').evaluate().isEmpty;
          i++) {
        await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 100)));
        await tester.pump(const Duration(milliseconds: 100));
      }
      final enter = find.text('Enter Battle');
      if (enter.evaluate().isNotEmpty) await tester.tap(enter);
      await _settle(tester);
      final keys = <String>{};
      void walk(Element e) {
        final k = e.widget.key;
        if (k is ValueKey<String>) keys.add(k.value);
        e.visitChildren(walk);
      }

      walk(tester.element(find.byType(FightScreen)));
      final mine = keys
          .where((k) => k.startsWith('fight_') || k.startsWith('tower_'))
          .toList()
        ..sort();
      // The story layout's own keys stay; nothing of the Tower's new scene,
      // plates or sheet shows in it.
      expect(
          mine,
          containsAll(size.height > 1000
              ? const [
                  'fight_backdrop',
                  'fight_board_skin',
                  'fight_figures',
                  'fight_ground_strip',
                  'fight_kept_row',
                ]
              // On the short phone the story fight keeps its own strip.
              : const ['fight_backdrop', 'fight_ground_strip']),
          reason: '${size.width}x${size.height}');
      expect(mine.where((k) => k.startsWith('tower_')), isEmpty,
          reason: 'no Tower key in a story fight');
      expect(tester.takeException(), isNull);
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpWidget(const SizedBox());
    }
  });
}
