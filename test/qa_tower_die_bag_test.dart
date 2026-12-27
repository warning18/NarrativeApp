// QA guard (v1.917 / v1.918): a die gained on a Tower floor goes to the BAG,
// shows in the floor's "Your dice" panel (new dot), and the player can put it
// in play with "Roll this die"; the choice is saved and the die in play moves.
//
// A saved run of a fixed seed (rules 2: a rules-1 climb is retired on load
// since v2.10.179) is put in "choosing" on a Level Up table of one card, a die
// the hero does not own (on rules 2 a die is a Level Up card: with no table
// named the pick gives nothing, towerPickRules2); the card is taken through
// the real offer screen, then the landing is used as a player does.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_dice.dart';
import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/main.dart';
import 'package:narrative_data_app/screens/level_up_screen.dart';

import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

void main() {
  testWidgets(
    'a die gained on a floor lands in the bag and can be put in play',
    (tester) async {
      mockTts();
      final data = towerDataFromAssets();
      final start = towerStart(
        seed: 5,
        raceId: 'human',
        professionId: 'warrior',
        data: data,
        events: 0,
        rules: 2,
      );
      final owned = {for (final d in towerDiceOf(start, data)) d.id};
      final startInPlay = towerDiceOf(
        start,
        data,
      ).firstWhere((d) => d.inPlay).id;
      final gained = [
        'void_die',
        'iron_die',
        'flame_die',
        'tide_die',
      ].firstWhere((id) => !owned.contains(id) && data.dice.containsKey(id));
      final run = start.copyWith(
        status: TowerStatus.choosing,
        offer: [TowerReward(TowerRewardKind.die, id: gained)],
        table: TowerTableKind.levelUp,
      );
      SharedPreferences.setMockInitialValues({
        towerRunPrefsKey: jsonEncode(run.toJson()),
        'tutorial_enabled': false,
      });

      usePhone(tester, const Size(412, 860));
      await tester.pumpWidget(const ProviderScope(child: MyApp()));

      Future<void> settle([int n = 6]) =>
          settleRounds(tester, rounds: n, realMs: 40);

      Future<void> tapKey(String key) async {
        final f = find.byKey(Key(key));
        for (var i = 0; i < 30 && f.evaluate().isEmpty; i++) {
          final vertical = find.byWidgetPredicate(
            (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
          );
          if (vertical.evaluate().isEmpty) break;
          await tester.drag(vertical.first, const Offset(0, -200));
          await tester.pump(const Duration(milliseconds: 100));
        }
        expect(f, findsWidgets, reason: 'no "$key" on the screen');
        await tester.ensureVisible(f.first);
        await tester.tap(f.first);
        await settle();
      }

      await settle(10);
      await tester.ensureVisible(find.byKey(const Key('menu_tower')));
      await tapKey('menu_tower');
      await tapKey('tower_continue');
      await settle(10);

      // Rules 2: the die is a card of the floor's Level Up table, on the
      // Tower's own table (no story Level Up screen, no spoils sheet).
      expect(
        find.byType(LevelUpScreen),
        findsNothing,
        reason: 'a rules-2 climb opened the story Level Up screen',
      );
      // take the die card
      await tapKey('tower_card_0');
      await tapKey('tower_take');
      await settle(10);

      // the landing: the Fight button is the die choice, one for each die the
      // hero owns (v2.10.139), the gained one among them
      expect(
        find.byKey(Key('tower_fight_$gained')),
        findsOneWidget,
        reason: '$gained is not offered to fight with after taking it',
      );
      expect(
        find.byKey(Key('tower_fight_$startInPlay')),
        findsOneWidget,
        reason: 'the die the hero started with left the bag',
      );

      // one tap fights with the gained die: it is put in play and saved
      await tapKey('tower_fight_$gained');
      final prefs = await SharedPreferences.getInstance();
      final saved = jsonDecode(
        prefs.getString(towerRunPrefsKey)!,
      ) as Map<String, dynamic>;
      expect(
        saved['die'],
        gained,
        reason: 'the die put in play was not saved (run died: ${saved['die']})',
      );
    },
  );
}
