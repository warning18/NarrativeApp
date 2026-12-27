// QA guard: the page of a Green Descent's gate (depths 6, 12, 18 and 24)
// prints words, not a string's key. On 2.10.440 depths 12 and 24 print
// `tower_boss_line_12` and `tower_boss_line_24` (#1778).
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_descent.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/providers/palette_provider.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';
import 'package:narrative_data_app/theme/stitched_ink.dart';

import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();
  tearDown(() => descentOverride = null);

  /// A descent standing on [depth], by the first way down each time.
  TowerRun at(int depth) {
    final run = descentStart(
      seed: 3,
      raceId: 'human',
      professionId: 'warrior',
      data: data,
    );
    final map = descentMapOfRun(run);
    final path = [map.entry.id];
    while (path.length < depth) {
      path.add(map.nextOf(path.last).first.id);
    }
    return run.copyWith(floor: depth, path: path);
  }

  testWidgets('a descent\'s gate prints no string key', (tester) async {
    await tester.runAsync(loadAppFonts);
    mockTts();
    descentOverride = true;
    final raw = <String>[];
    for (final depth in [6, 12, 18, 24]) {
      SharedPreferences.setMockInitialValues({
        'app_language': 'en',
        'tutorial_enabled': false,
        'tower_run_v1': jsonEncode(at(depth).toJson()),
      });
      usePhone(tester, const Size(412, 860));
      final container = ProviderContainer();
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            key: UniqueKey(),
            theme: buildAppTheme(
              container.read(appPaletteProvider).schemeFor(Brightness.light),
            ),
            home: const TowerFloorScreen(),
          ),
        ),
      );
      await settleRounds(tester, rounds: 12, realMs: 20);
      expect(
        find.byKey(const Key('tower_floor_label')),
        findsOneWidget,
        reason: 'depth $depth',
      );
      for (final t in tester.widgetList<Text>(find.byType(Text))) {
        final words = t.data ?? t.textSpan?.toPlainText() ?? '';
        if (RegExp(r'^[a-z]+(_[a-z0-9]+)+$').hasMatch(words)) {
          raw.add('depth $depth: $words');
        }
      }
      await tester.pumpWidget(const SizedBox());
      container.dispose();
    }
    expect(raw, isEmpty);
  });
}
