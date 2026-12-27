// The opened Gear pouch: each card shows the item it gives (its own icon, the
// user's ask of 7 December 2026) in place of the generic gear picture.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_pouch.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';
import 'package:narrative_data_app/utils/pixel_icons/item_icons.dart';

import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();
  setUp(() => towerPouchOverride = true);
  tearDown(() => towerPouchOverride = null);

  testWidgets('a gear card shows its item, not the generic picture', (
    tester,
  ) async {
    await tester.runAsync(loadAppFonts);
    mockTts();
    final start = towerStart(
      seed: 5,
      raceId: 'human',
      professionId: 'warrior',
      rules: 7,
      data: data,
    );
    final run = towerAfterFight(
      start.copyWith(floor: 3),
      data,
      won: true,
      healthLeft: start.health,
    );
    SharedPreferences.setMockInitialValues({
      'tower_run_v1': jsonEncode(run.toJson()),
      'tutorial_enabled': false,
    });
    usePhone(tester, const Size(412, 860));
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: TowerFloorScreen())),
    );
    await settleRounds(tester, rounds: 30, realMs: 20);
    await tester.tap(find.byKey(const Key('tower_pouch_0')));
    await settleRounds(tester, rounds: 30, realMs: 20);
    final art = find.byWidgetPredicate(
      (w) =>
          w.key is ValueKey<String> &&
          (w.key as ValueKey<String>).value.startsWith('tower_gear_art_'),
    );
    expect(art, findsWidgets, reason: 'the gear cards show their items');
    for (final e in art.evaluate()) {
      final id = (e.widget.key as ValueKey<String>).value.substring(
            'tower_gear_art_'.length,
          );
      expect(
        ItemIcons.allIds.contains(id),
        isTrue,
        reason: '$id has its own icon',
      );
    }
    expect(tester.takeException(), isNull);
  });
}
