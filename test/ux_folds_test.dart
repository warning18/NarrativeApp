// The UX pass of v1.201: sections fold and remember it, the inventory
// lays its slots out in boxes at phone width, the Character tab keeps
// three tabs (v1.267) and no Clans card.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/providers/player_session_provider.dart';
import 'package:narrative_data_app/screens/character_screen.dart';
import 'package:narrative_data_app/screens/inventory_screen.dart';
import 'package:narrative_data_app/widgets/ink_fold.dart';

import 'support/pump.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('a fold hides its body, and the choice is kept', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: InkFold(
              id: 'demo',
              title: 'Places you know',
              count: 2,
              children: [Text('Alster'), Text('The cove')],
            ),
          ),
        ),
      ),
    );
    expect(find.text('Alster'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    await tester.tap(find.byKey(const Key('fold_demo')));
    await tester.pumpAndSettle();
    expect(find.text('Alster'), findsNothing);
    final container = ProviderScope.containerOf(
      tester.element(find.byKey(const Key('fold_demo'))),
    );
    expect(container.read(foldedSectionsProvider), contains('demo'));
    await tester.tap(find.byKey(const Key('fold_demo')));
    await tester.pumpAndSettle();
    expect(find.text('Alster'), findsOneWidget);
  });

  testWidgets('the inventory lays its slots out as tiles at phone width', (
    tester,
  ) async {
    usePhone(tester, const Size(360, 800));
    final container = ProviderContainer();
    addTearDown(container.dispose);
    // The notifier reads its saved game first; the session loads after.
    final notifier = container.read(playerSessionProvider.notifier);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await tester.runAsync(
      () => notifier.loadSession(
        PlayerSession.fromJson({
          'raceId': 'human',
          'professionId': 'warrior',
          'inventoryItemIds': ['sword_001', 'armor_leather'],
          'equippedItemIds': ['sword_001'],
        }),
      ),
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: InventoryScreen()),
      ),
    );
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byKey(const Key('slot_Weapon')), findsOneWidget);
    expect(find.byKey(const Key('slot_Top')), findsOneWidget);
    expect(find.text('EQUIPMENT'), findsOneWidget);
    // The worn sword says where it is worn, and offers to be taken off.
    expect(find.byKey(const Key('slot_Dice')), findsOneWidget);
    expect(find.byKey(const Key('inv_action_sword_001')), findsOneWidget);
    expect(find.text('Take off'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'the Character tab has three tabs, the perks in Gifts, and no Clans card',
    (tester) async {
      usePhone(tester, const Size(360, 800));
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: Scaffold(body: CharacterScreen(embedded: true)),
          ),
        ),
      );
      final container = ProviderScope.containerOf(
        tester.element(find.byType(CharacterScreen)),
      );
      // The notifier reads its saved game first; the session loads after.
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)),
      );
      await tester.runAsync(
        () => container
            .read(playerSessionProvider.notifier)
            .loadSession(
              PlayerSession.fromJson({
                'raceId': 'human',
                'professionId': 'warrior',
                // The clans are open (feature ladder): Gifts shows.
                'flags': ['feat_clans'],
              }),
            ),
      );
      for (var i = 0; i < 10; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 200)),
        );
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(
        find.byKey(const Key('character_clans'), skipOffstage: false),
        findsNothing,
      );
      // v1.267: three tabs under the header; perks sit in Gifts.
      for (final k in ['overview', 'gifts', 'pages']) {
        expect(find.byKey(Key('character_tab_$k')), findsOneWidget);
      }
      expect(find.byKey(const Key('character_perks')), findsNothing);
      await tester.tap(find.byKey(const Key('character_tab_gifts')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('character_perks')), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
