// The bookmark panel's tabs in French: Stats in its short word (« Carac. »,
// as on the banner), so it never shrinks far below Équipement, Dés and Sorts.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/screens/tower/tower_discovery.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';

import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_screens_152.dart';

void main() {
  setUp(() => towerDiscoveryOn = false);
  testWidgets('the panel\'s Stats tab reads « Carac. » in French', (
    tester,
  ) async {
    await tester.runAsync(loadAppFonts);
    mockTts();
    final run = climb152(3).copyWith(status: TowerStatus.climbing);
    SharedPreferences.setMockInitialValues({
      'tutorial_enabled': false,
      'app_language': 'fr',
      ...runPrefs152(run),
      'tower_run_v1': jsonEncode(run.toJson()),
    });
    usePhone(tester, const Size(360, 780));
    final c = ProviderContainer();
    addTearDown(c.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: const MaterialApp(home: TowerFloorScreen()),
      ),
    );
    await settleRounds(tester, rounds: 30, realMs: 30);
    await tester.tap(
      find.byKey(const Key('tower_bookmark_dice')),
      warnIfMissed: false,
    );
    await settleRounds(tester, rounds: 20, realMs: 40);
    final panel = find.byKey(const Key('tower_bookmark_panel_dice'));
    expect(panel, findsOneWidget);
    expect(
      find.descendant(of: panel, matching: find.text('Carac.')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: panel, matching: find.text('Caractéristiques')),
      findsNothing,
    );
  });
}
