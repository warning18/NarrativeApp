// QA guard (the user's screenshot of 9 December, fixed in v2.10.285): on the
// live rules a floor won with no loot table (rules 17 deals it every 3
// floors: floors 2, 3, 5, 6, 8, 9 ...) and no Level Up shows no "Choose one
// reward" and a Continue that reaches the next floor. UX's own test holds a
// table emptied by hand on rules 7; this wins real floors on the live rules
// and plays Continue through the real screens.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';

import 'support/bundle.dart';
import 'support/fonts.dart';
import 'support/tower_guard_runs.dart';
import 'support/tower_screens_152.dart';

void main() {
  freshBundlePerTest();

  for (final floor in [2, 3, 5, 6, 8, 9]) {
    testWidgets('floor $floor won: no empty choice, Continue moves on', (
      tester,
    ) async {
      expect(
        towerLootFloorOf(towerRulesLive, floor),
        isFalse,
        reason: 'floor $floor deals loot: pick the non-loot floors',
      );
      final base = guardClimb(3, events: 0);
      final run = guardWon(base, floor);
      // The state the player meets: a bare floor, no Level Up, no card.
      expect(run.offer, isEmpty, reason: 'floor $floor dealt cards');
      expect(run.table, isNull, reason: 'floor $floor dealt ${run.table}');
      await tester.runAsync(loadAppFonts);
      final rig = Rig152(tester, '/tmp/qa_empty_table', AppLanguage.en);
      await rig.boot(runPrefs152(run), size: const Size(412, 860));
      await rig.openTower();
      await tester.tapAt(const Offset(5, 500));
      await rig.settle(10);
      expect(
        find.text('Choose one reward'),
        findsNothing,
        reason: 'an empty table says "Choose one reward"',
      );
      expect(rig.has('tower_refuse'), isTrue, reason: 'no Continue button');
      expect(await rig.tapKey('tower_refuse'), isTrue);
      await rig.settle(40);
      final raw = await tester.runAsync(
        () async =>
            (await SharedPreferences.getInstance()).getString(towerRunPrefsKey),
      );
      final after = TowerRun.fromJson(jsonDecode(raw!) as Map<String, dynamic>);
      expect(
        after.floor,
        floor + 1,
        reason: 'Continue did not reach the next floor',
      );
    });
  }
}
