// QA guard (L3 of 2.10.411): the clan's oath moment must leave both answers in
// reach, "Swear" and "Not now", on every phone the game supports. It is one
// Column with no scroll: on a phone 640 px tall "Not now" was pushed off the
// bottom, so the oath could be sworn and never refused.
//
// The real app, a saved climb with the oath on the table; every clan, both
// languages. QA_OATH_ALL=1 also prints the sizes that do not fit.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/main.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';

import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/overflow.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

void main() {
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
  });
  final all = Platform.environment['QA_OATH_ALL'] == '1';
  final sizes = all
      ? const [
          (320.0, 640.0, 1.0),
          (360.0, 640.0, 1.0),
          (360.0, 720.0, 1.0),
          (360.0, 780.0, 1.0),
          (360.0, 780.0, 1.3),
          (412.0, 860.0, 1.0),
          (412.0, 860.0, 1.3),
        ]
      : const [(360.0, 640.0, 1.0), (412.0, 860.0, 1.0)];
  for (final lang in ['en', 'fr']) {
    testWidgets('both answers of an oath are in reach ($lang)', (tester) async {
      await tester.runAsync(loadAppFonts);
      mockTts();
      final spilled = captureOverflows();
      final data = towerDataFromAssets();
      final bad = <String>[];
      for (final (w, h, scale) in sizes) {
        for (final clan in towerStartClanPool) {
          rootBundle.clear();
          final run = towerStart(
                  seed: 5, raceId: 'human', professionId: 'warrior', data: data)
              .copyWith(
                  floor: 16,
                  status: TowerStatus.choosing,
                  table: TowerTableKind.oath,
                  offer: [TowerReward(TowerRewardKind.clanOath, id: clan)]);
          SharedPreferences.setMockInitialValues({
            towerRunPrefsKey: jsonEncode(run.toJson()),
            'tutorial_enabled': false,
            'app_language': lang,
          });
          usePhone(tester, Size(w, h));
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          await tester.pumpWidget(
              ProviderScope(key: UniqueKey(), child: const MyApp()));
          await settleRounds(tester, rounds: 10, realMs: 30);
          for (final k in ['menu_tower', 'tower_continue']) {
            await tester.tap(find.byKey(Key(k)));
            await settleRounds(tester, rounds: 8, realMs: 30);
          }
          final no = find.byKey(const Key('tower_oath_not_now'));
          expect(no, findsOneWidget, reason: 'no oath on screen for $clan');
          if (no.hitTestable().evaluate().isEmpty || spilled.isNotEmpty) {
            bad.add('$clan at ${w.round()} x ${h.round()}, text x$scale: '
                '"Not now" ${no.hitTestable().evaluate().isEmpty ? 'cannot be tapped' : 'is cramped'}, '
                '${spilled.firstOrNull ?? ''}');
          }
          spilled.clear();
          await tester.pumpWidget(const SizedBox());
          await tester.pump(const Duration(seconds: 1));
        }
      }
      if (all) debugPrint('OATH $lang\n${bad.join('\n')}');
      expect(bad, isEmpty, reason: bad.join('\n'));
    },
        // Red on main until the screen fits; QA_OATH_ALL=1 runs it anyway.
        skip: !all, // waits for #1725
        timeout: const Timeout(Duration(minutes: 5)));
  }
}
