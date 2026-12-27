// The fanned hand answers where its cards are drawn (v2.10.135): a rotated
// card used to take taps in its upright box, so the third card's drawn edge,
// mostly out of that box at 360 px, did nothing.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/widgets/clan_offer_gifts.dart';

import 'support/pump.dart';

void main() {
  testWidgets('every card takes a tap at its drawn corner, topmost wins', (
    tester,
  ) async {
    usePhone(tester, const Size(360, 780));
    final taps = <int>[];
    final keys = [for (var i = 0; i < 3; i++) Key('fan_card_$i')];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Align(
            alignment: Alignment.bottomCenter,
            child: ClanHandFan(
              cards: [
                for (var i = 0; i < 3; i++)
                  Container(width: 208, height: 344, color: Colors.teal),
              ],
              keys: keys,
              lit: -1,
              onTap: taps.add,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    // The card as drawn: a child of the rotation, whatever the tap box.
    Finder drawn(int i) => find
        .descendant(
          of: find.byKey(ValueKey('hand_slot_$i')),
          matching: find.byType(FittedBox),
        )
        .first;
    // The third card's drawn top-right corner sits outside its upright box
    // (the fan's lean); the middle card's top-left is clear of the first.
    final right = tester.getTopRight(drawn(2)) + const Offset(-6, 8);
    await tester.tapAt(right);
    await tester.pump();
    expect(taps, [2]);
    final left = tester.getTopLeft(drawn(1)) + const Offset(6, 8);
    await tester.tapAt(left);
    await tester.pump();
    expect(taps, [2, 1]);
  });
}
