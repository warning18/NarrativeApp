// The merchant's card when the Hooded Stranger keeps the stall (v2.10.405):
// his name, his words and his caped figure with the banner; the
// Stair-Chandler's otherwise.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/screens/tower/tower_merchant_keeper.dart';
import 'package:narrative_data_app/screens/tower/tower_peaceful_cards.dart';

Widget _card({required bool stranger, String? rare, TowerKeeper? keeper}) =>
    ProviderScope(
      child: MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: TowerMerchantRoom(
              wallet: 12,
              stock: const [],
              stranger: stranger,
              rare: rare,
              keeper: keeper,
            ),
          ),
        ),
      ),
    );

void main() {
  testWidgets('the Stranger wears his own name, words and figure', (
    tester,
  ) async {
    await tester.pumpWidget(_card(stranger: true));
    await tester.pump();
    expect(find.byKey(const Key('tower_npc_caped')), findsOneWidget);
    expect(find.byKey(const Key('tower_npc_chandler')), findsNothing);
    expect(find.text('The Hooded Stranger'), findsOneWidget);
    expect(find.text('The Stair-Chandler'), findsNothing);

    await tester.pumpWidget(_card(stranger: false));
    await tester.pump();
    expect(find.byKey(const Key('tower_npc_chandler')), findsOneWidget);
    expect(find.byKey(const Key('tower_npc_caped')), findsNothing);
    expect(find.text('The Stair-Chandler'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a rare merchant wears his own figure and name (v2.10.407)', (
    tester,
  ) async {
    for (final (keeper, rare) in [
      (TowerKeeper.skillSeller, 'skills'),
      (TowerKeeper.diceSeller, 'dice'),
      (TowerKeeper.relicSeller, 'relics'),
    ]) {
      await tester.pumpWidget(
        _card(stranger: false, rare: rare, keeper: keeper),
      );
      await tester.pump();
      expect(
        find.byKey(Key('tower_npc_${keeper.name}')),
        findsOneWidget,
        reason: keeper.name,
      );
      expect(find.byKey(const Key('tower_npc_chandler')), findsNothing);
      expect(find.byKey(const Key('tower_npc_caped')), findsNothing);
    }
    // The three named, as the key guard reads them.
    for (final key in const [
      'tower_npc_skillSeller',
      'tower_npc_diceSeller',
      'tower_npc_relicSeller',
    ]) {
      expect(key, startsWith('tower_npc_'));
    }
    expect(tester.takeException(), isNull);
  });
}
