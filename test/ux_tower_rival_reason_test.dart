// Why the rival came (v2.10.336, rules 22): one line under the rival's words
// on its card and in its pop-in, naming the clan or the foe (Core's
// towerRivalReasonOf, Narrative's words); a climb begun on rules 21 has no
// reason, so no line.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_events.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart'
    show towerRunPrefsKey;
import 'package:narrative_data_app/screens/tower/tower_popins.dart';
import 'package:narrative_data_app/screens/tower/tower_rival_reason.dart';

import 'support/fonts.dart';
import 'support/pump.dart';
import 'support/tower_screens_152.dart';

void main() {
  Future<void> show(WidgetTester tester, TowerRun run, Widget child) async {
    await tester.runAsync(loadAppFonts);
    SharedPreferences.setMockInitialValues({
      towerRunPrefsKey: jsonEncode(run.toJson()),
    });
    usePhone(tester, const Size(412, 892));
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Scaffold(body: Material(child: child)),
        ),
      ),
    );
    for (var i = 0; i < 20; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  final base = climb152(5, rules: 22).copyWith(floor: 21);

  testWidgets('a clan reason names the clan, on the card and in the pop-in', (
    tester,
  ) async {
    final run = base.copyWith(antagonised: {'crows'});
    await show(tester, run, const TowerRivalWhy());
    expect(find.byKey(const Key('tower_rival_reason')), findsOneWidget);
    expect(find.textContaining('Crows'), findsOneWidget);
    await show(
      tester,
      run,
      TowerEventIntro(kind: TowerEventKind.rival, onTap: () {}),
    );
    expect(find.byKey(const Key('tower_rival_reason')), findsOneWidget);
    expect(find.textContaining('you took gifts'), findsOneWidget);
  });

  testWidgets('a hunter reason names the foe', (tester) async {
    await show(
      tester,
      base.copyWith(slain: {'slum_thug': 12}),
      const TowerRivalWhy(),
    );
    expect(find.textContaining('Slum Thug'), findsOneWidget);
    expect(find.textContaining('you have slain so many'), findsOneWidget);
  });

  testWidgets('another event\'s pop-in carries no reason line', (tester) async {
    await show(
      tester,
      base.copyWith(antagonised: {'crows'}),
      TowerEventIntro(kind: TowerEventKind.shortcut, onTap: () {}),
    );
    expect(find.byKey(const Key('tower_rival_reason')), findsNothing);
  });

  testWidgets('a climb of rules 21 shows no line', (tester) async {
    final old = climb152(5, rules: 21).copyWith(floor: 21);
    await show(tester, old, const TowerRivalWhy());
    expect(find.byKey(const Key('tower_rival_reason')), findsNothing);
  });
}
