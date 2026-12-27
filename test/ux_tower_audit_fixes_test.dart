// QA's audit of v2.10.165 (#1399, #1402), the screens' half: the Clans tab
// follows the Clan rank Settings switch (not only the constant), and a
// Bargain's own taken / refused line is shown in place of the generic one.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_clan_rank.dart';
import 'package:narrative_data_app/data/tower/tower_events.dart';
import 'package:narrative_data_app/data/tower/tower_fresh.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/screens/tower/tower_event_card.dart';
import 'package:narrative_data_app/screens/tower/tower_marks_screen.dart';

import 'support/pump.dart';

void main() {
  testWidgets('the Clans tab shows with clan rank (#1399)', (tester) async {
    // Clan rank is a rule of the game since v2.10.197 (pinned off for the
    // suite in flutter_test_config.dart).
    towerClanRankOverride = true;
    addTearDown(() => towerClanRankOverride = false);
    SharedPreferences.setMockInitialValues({
      towerMarksPrefsKey: jsonEncode(const TowerProgress(marks: 5).toJson()),
    });
    usePhone(tester, const Size(400, 2000));
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: TowerMarksScreen())),
    );
    await settleRounds(tester, rounds: 15, realMs: 30);
    expect(
      find.byKey(const Key('tower_marks_tab_3')),
      findsOneWidget,
      reason: 'clan rank on',
    );
  });

  testWidgets('a Bargain taken or refused has its own character\'s line', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'app_language': 'en'});
    usePhone(tester, const Size(360, 600));
    Future<void> show(TowerBargainDeal? deal, bool taken) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: TowerEventResultLine(
                TowerEventResult(
                  kind: TowerEventKind.bargain,
                  passed: taken,
                  from: 4,
                  to: 5,
                ),
                deal: deal,
                rolls: false,
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));
    }

    await show(TowerBargainDeal.broker, true);
    expect(find.text('The cup goes in, the coins come up.'), findsOneWidget);
    await show(TowerBargainDeal.broker, false);
    expect(find.text('You walk past the ladle.'), findsOneWidget);
    // The Tally-Clerk (and a result with no deal): the generic lines.
    await show(TowerBargainDeal.tally, true);
    expect(find.text('The bargain is struck.'), findsOneWidget);
    await show(null, false);
    expect(find.text('You refuse the bargain.'), findsOneWidget);
  });
}
