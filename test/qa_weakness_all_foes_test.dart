// QA guard (weaknesses from the start, v1.994 to v1.996): for every distinct
// set of weaknesses and resistances in enemies.json (one foe each), a party
// that has never met the foe sees its weakness marks on the nameplate and none
// of its resistances; once it has beaten the foe's kind it sees both. The two
// rules of Core, drawn by UX, checked over all the data rather than one rat.
//
// Since 2.10.545 (the user's yes of 28 December 2026 to QA's newcomer review)
// the plate marks a weakness only when the party can strike with its element:
// the hero here holds a die with a face of every element, so every mark is
// due. A hero with a plain die sees none on the plate, and the foe's sheet
// still tells them all.
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/combat/battlefield_condition.dart';
import 'package:narrative_data_app/combat/encounter.dart';
import 'package:narrative_data_app/combat/enemy_intent.dart' show elementLabel;
import 'package:narrative_data_app/combat/fight_goal.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/l10n/app_strings.dart';
import 'package:narrative_data_app/main.dart';
import 'package:narrative_data_app/providers/fight_random_provider.dart';
import 'package:narrative_data_app/providers/player_session_provider.dart';
import 'package:narrative_data_app/screens/fight_screen.dart';
import 'support/pump.dart';
import 'support/mocks.dart';

void main() {
  testWidgets('weaknesses show from the start, resistances are learned',
      (tester) async {
    mockTts();
    final all =
        jsonDecode(File('assets/gamedata/enemies.json').readAsStringSync())
            as Map<String, dynamic>;
    // A few foes that between them carry every element as a weakness and as
    // a resistance (a greedy cover of the data), so the pass stays short.
    final foes = <String, Set<String>>{};
    all.forEach((id, v) {
      if (v is! Map || v['enemyName'] == null) return;
      foes[id] = {
        for (final e in (v['weakTo'] as List?) ?? const []) 'weak $e',
        for (final e in (v['resists'] as List?) ?? const []) 'resist $e',
      };
    });
    final todo = {for (final s in foes.values) ...s};
    final picked = <String>[];
    while (todo.isNotEmpty) {
      final best = foes.entries.reduce((a, b) =>
          a.value.intersection(todo).length >= b.value.intersection(todo).length
              ? a
              : b);
      if (best.value.intersection(todo).isEmpty) break;
      picked.add(best.key);
      todo.removeAll(best.value);
    }
    expect(picked.length, greaterThan(3));
    // And one with neither, which shows no mark at all.
    picked.add(foes.entries.firstWhere((e) => e.value.isEmpty).key);

    final elements = {
      for (final v in all.values)
        if (v is Map)
          for (final e in (v['weakTo'] as List?) ?? const []) '$e',
    };
    Map<String, dynamic> die(String id, Iterable<String> of) => {
          'diceName': id,
          'numberOfFaces': of.length,
          'faces': [
            for (final e in of)
              {'faceName': e, 'type': 'Attack', 'value': 1, 'element': e},
          ],
        };
    SharedPreferences.setMockInitialValues({
      'tutorial_enabled': false,
      'gamedb_dice': jsonEncode({
        ...jsonDecode(File('assets/gamedata/dice.json').readAsStringSync())
            as Map<String, dynamic>,
        'qa_every_die': die('qa_every_die', elements),
        'qa_plain_die': die('qa_plain_die', const ['None', 'None']),
      }),
    });
    usePhone(tester, const Size(390, 844));
    await tester.pumpWidget(ProviderScope(
        overrides: [fightRandomProvider.overrideWithValue(() => Random(7))],
        child: const MyApp()));
    await settleApp(tester);
    final c =
        ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));
    await tester.runAsync(
        () => c.read(appLanguageProvider.notifier).setLanguage(AppLanguage.en));
    Future<void> session(Map<String, int> kills, String dieId) =>
        tester.runAsync(() => c
            .read(playerSessionProvider.notifier)
            .loadSession(PlayerSession.fromJson({
              'raceId': 'human',
              'professionId': 'warrior',
              'ownedDiceIds': [dieId],
              'equippedDiceId': dieId,
              'enemyKillCounts': kills,
            })));

    int marks(String kind) => find
        .byWidgetPredicate(
            (w) => w.key.toString().contains('fight_mark_${kind}_'))
        .evaluate()
        .length;
    Future<void> open(String id, Map<String, dynamic> data) async {
      tester
          .state<NavigatorState>(find.byType(Navigator).first)
          .push(MaterialPageRoute<bool>(
              builder: (_) => FightScreen(
                    enemyId: id,
                    enemy: {...data, 'skillMoves': const <dynamic>[]},
                    modifiers: const EncounterModifiers(
                        forcedCondition: BattlefieldCondition.ambush,
                        forcedGoal: FightGoal.slay),
                  )));
      await settleApp(tester);
      await tester.tapAt(const Offset(4, 300));
      await settleApp(tester);
      final enter = find.text('Enter Battle');
      if (enter.evaluate().isNotEmpty) {
        await tester.ensureVisible(enter);
        await tester.pump();
        await tester.tap(enter);
        await settleApp(tester);
      }
    }

    final problems = <String>[];
    for (final id in picked) {
      final data = Map<String, dynamic>.from(all[id] as Map);
      final weak = ((data['weakTo'] as List?) ?? const []).length;
      final resist = ((data['resists'] as List?) ?? const []).length;
      // Beating the kind teaches only resistances: a foe with none is met once.
      for (final met in [false, if (resist > 0) true]) {
        await session(met ? {id: 1} : <String, int>{}, 'qa_every_die');
        await open(id, data);
        final w = marks('weak');
        final r = marks('resist');
        if (w != weak) {
          problems.add('$id (met $met): $w weak marks, data has $weak');
        }
        final wantResist = met ? resist : 0;
        if (r != wantResist) {
          problems.add('$id (met $met): $r resist marks, expected $wantResist');
        }
        tester.takeException();
        tester.state<NavigatorState>(find.byType(Navigator).first).pop();
        await settleApp(tester);
      }
    }
    expect(problems, isEmpty);

    // Out of the party's reach: nothing on the plate, all of it in the sheet.
    final id = picked.reduce((a, b) =>
        ((all[a] as Map)['weakTo'] as List? ?? const []).length >=
                ((all[b] as Map)['weakTo'] as List? ?? const []).length
            ? a
            : b);
    final data = Map<String, dynamic>.from(all[id] as Map);
    final weakTo = [for (final e in data['weakTo'] as List) '$e'];
    expect(weakTo, isNotEmpty);
    await session(<String, int>{}, 'qa_plain_die');
    await open(id, data);
    expect(marks('weak'), 0, reason: '$id: no strike of $weakTo');
    // On the foe's name: its marks and its chips have a press of their own.
    await tester.longPress(find.descendant(
        of: find.byKey(const Key('enemy_slot_enemy_0')),
        matching: find.textContaining('${data['enemyName']}')));
    await settleApp(tester);
    final told = [
      for (final t in tester.widgetList<RichText>(find.byType(RichText)))
        t.text.toPlainText(),
    ].where((t) => t.contains(trFor(AppLanguage.en, 'weak_to_label')));
    expect(told, isNotEmpty, reason: '$id: the sheet names its weaknesses');
    for (final e in weakTo) {
      expect(
          told.any((t) => t.contains(elementLabel(e, AppLanguage.en))), isTrue,
          reason: '$id: $e in ${told.toList()}');
    }
    tester.takeException();
  }, timeout: const Timeout(Duration(minutes: 4)));
}
