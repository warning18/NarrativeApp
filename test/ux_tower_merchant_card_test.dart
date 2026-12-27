// The merchant opens behind its sudden-event card, like the other events (the
// user, 7 December 2026: card, then the room, every time): the card first, a
// tap opens the room with its goods.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_doors.dart';
import 'package:narrative_data_app/data/tower/tower_events.dart';
import 'package:narrative_data_app/data/tower/tower_pouch.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';

import 'support/fonts.dart';
import 'support/pump.dart';
import 'support/tower_screens_152.dart';

void main() {
  setUp(() {
    towerPouchOverride = false;
    towerDoorsOverride = false;
  });
  tearDown(() {
    towerPouchOverride = null;
    towerDoorsOverride = null;
  });

  testWidgets('the merchant: its card first, a tap opens the room', (
    tester,
  ) async {
    await tester.runAsync(loadAppFonts);
    final run = findEvent152(TowerEventKind.merchant, [
      4,
      6,
      7,
      8,
      9,
      11,
      12,
      13,
    ]);
    expect(run, isNotNull);
    SharedPreferences.setMockInitialValues({
      ...runPrefs152(run!),
      'tutorial_enabled': false,
    });
    usePhone(tester, const Size(412, 860));
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: TowerFloorScreen())),
    );
    await settleRounds(tester, rounds: 40, realMs: 40);
    expect(
      find.byKey(const Key('tower_event_intro')),
      findsOneWidget,
      reason: 'the merchant shows its card first',
    );
    await tester.tap(find.byKey(const Key('tower_event_intro')));
    await settleRounds(tester, rounds: 12, realMs: 30);
    expect(find.byKey(const Key('tower_event_intro')), findsNothing);
    expect(
      find.byKey(const Key('tower_merchant')),
      findsOneWidget,
      reason: 'the tap opens the room',
    );
    expect(find.byKey(const Key('tower_store_menu')), findsOneWidget);
    expect(find.byKey(const Key('tower_merchant_leave')), findsOneWidget);
  });
}
