// A climb begun under the Tower's first rules (rules 1) is closed as it
// loads (towerRetireOldRules, the user's answer 3a of 5 December 2026): a
// retreat, its record, marks and mastery kept, its end screen saying why.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/l10n/app_strings.dart';
import 'package:narrative_data_app/screens/tower/tower_end_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_providers.dart';
import 'package:narrative_data_app/screens/tower/tower_start_screen.dart';

import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();
  TowerRun climb(int rules) => towerStart(
        seed: 5,
        raceId: 'human',
        professionId: 'warrior',
        rules: rules,
        data: data,
      ).copyWith(floor: 6, health: 9);

  setUp(() => towerRetireOldRulesOn = true);
  tearDown(() => towerRetireOldRulesOn = false);

  Future<TowerController> opened() async {
    final controller = TowerController();
    for (var i = 0; i < 50 && controller.state.value == null; i++) {
      await Future<void>.delayed(Duration.zero);
    }
    return controller;
  }

  test('only an open rules-1 climb is retired', () {
    expect(towerRulesLive, greaterThanOrEqualTo(towerRulesPlayable));
    final old = climb(1);
    final retired = towerRetireOldRules(old)!;
    expect(retired.status, TowerStatus.abandoned);
    expect(retired.floor, old.floor);
    expect(towerRetireOldRules(climb(2)), isNull);
    expect(towerRetireOldRules(climb(towerRulesLive)), isNull);
    // Already over: left as it ended.
    expect(towerRetireOldRules(towerAbandon(old)), isNull);
    // Off (the test suite's default): left as it was.
    towerRetireOldRulesOn = false;
    expect(towerRetireOldRules(old), isNull);
    towerRetireOldRulesOn = true;
  });

  test('left at a table, the floor just won stays cleared (#1423)', () {
    for (final rules in [1, towerRulesLive]) {
      final table = climb(rules).copyWith(status: TowerStatus.choosing);
      final left = towerAbandon(table);
      expect(left.status, TowerStatus.abandoned);
      expect(left.leftAtTable, isTrue);
      expect(left.floorsCleared, table.floorsCleared);
      expect(left.floorsCleared, 6);
      expect(left.marksEarned, table.marksEarned);
      // Saved and read back the same; a run left mid-floor saves nothing.
      final back = TowerRun.fromJson(
        jsonDecode(jsonEncode(left.toJson())) as Map<String, dynamic>,
      );
      expect(back.leftAtTable, isTrue);
      expect(back.floorsCleared, 6);
      final climbing = towerAbandon(climb(rules));
      expect(climbing.leftAtTable, isFalse);
      expect(climbing.floorsCleared, 5);
      expect(climbing.toJson().containsKey('leftAtTable'), isFalse);
    }
    // Retired on load at a table: the same.
    final retired = towerRetireOldRules(
      climb(1).copyWith(status: TowerStatus.choosing),
    )!;
    expect(retired.floorsCleared, 6);
  });

  test('it loads as ended, its marks and mastery banked', () async {
    final old = climb(1);
    SharedPreferences.setMockInitialValues({
      towerRunPrefsKey: jsonEncode(old.toJson()),
    });
    final controller = await opened();
    final state = controller.state.value!;
    expect(state.run, isNull);
    expect(state.oldRules, isTrue);
    expect(state.leftMidway, isFalse);
    final retired = towerAbandon(old);
    expect(state.fightLeft!.toJson(), retired.toJson());
    expect(
      state.progress.toJson(),
      const TowerProgress().afterRun(retired).toJson(),
    );
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(towerRunPrefsKey), isNull);
    controller.dispose();

    // A climb on today's rules loads as it was.
    final live = climb(towerRulesLive);
    SharedPreferences.setMockInitialValues({
      towerRunPrefsKey: jsonEncode(live.toJson()),
    });
    final plain = await opened();
    expect(plain.state.value!.run!.toJson(), live.toJson());
    expect(plain.state.value!.oldRules, isFalse);
    plain.dispose();
  });

  testWidgets('the end screen says why, in English and French', (tester) async {
    mockTts();
    for (final lang in AppLanguage.values) {
      SharedPreferences.setMockInitialValues({
        'app_language': lang.name,
        towerRunPrefsKey: jsonEncode(climb(1).toJson()),
        'tutorial_enabled': false,
      });
      usePhone(tester, const Size(412, 900));
      final container = ProviderContainer();
      addTearDown(container.dispose);
      await container.read(appLanguageProvider.notifier).setLanguage(lang);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(key: UniqueKey(), home: const TowerStartScreen()),
        ),
      );
      for (var i = 0; i < 30; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(tester.takeException(), isNull, reason: lang.name);
      expect(find.byType(TowerEndScreen), findsOneWidget, reason: lang.name);
      expect(
        find.text(trFor(lang, 'tower_old_climb_ended')),
        findsOneWidget,
        reason: lang.name,
      );
      expect(find.byKey(const Key('tower_end_old_rules')), findsOneWidget);
      expect(
        trFor(lang, 'tower_old_climb_ended'),
        isNot('tower_old_climb_ended'),
      );
      expect(find.text(trFor(lang, 'tower_fight_left')), findsNothing);
    }
  });
}
