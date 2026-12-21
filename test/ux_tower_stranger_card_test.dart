// The merchant's card when the Hooded Stranger keeps the stall (v2.10.405):
// his name, his words and his caped figure with the banner; the
// Stair-Chandler's otherwise.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/screens/tower/tower_peaceful_cards.dart';

Widget _card({required bool stranger}) => ProviderScope(
    child: MaterialApp(
        home: Scaffold(
            body: SingleChildScrollView(
                child: TowerMerchantRoom(
                    wallet: 12, stock: const [], stranger: stranger)))));

void main() {
  testWidgets('the Stranger wears his own name, words and figure',
      (tester) async {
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
}
