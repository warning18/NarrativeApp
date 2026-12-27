// The story's clan offer keeps its fan as it was (the manager's read of
// #1952): the Tower's hand pushes the others aside only with `apart`; a
// ClanHandFan without it lays three cards, the middle one held, exactly as
// main 373ff6b65 did (same left, rise, size, lean and draw order).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/widgets/clan_offer_gifts.dart';

void main() {
  testWidgets("the story's fan of three, the middle card held, as on main", (
    tester,
  ) async {
    tester.view.physicalSize = const Size(384, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final keys = [for (var i = 0; i < 3; i++) GlobalKey()];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Align(
            alignment: Alignment.topCenter,
            child: ClanHandFan(
              keys: keys,
              lit: 1,
              onTap: (_) {},
              cards: [
                for (var i = 0; i < 3; i++)
                  SizedBox(
                    width: 210,
                    height: 346,
                    child: ColoredBox(color: Colors.primaries[i]),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Main's numbers at 384 wide (8 dp padding each side: 368): a card 210
    // x 346, at rest 0.66 (138.6 wide), held 0.84 (176.4), a step of
    // (368 - 138.6) / 2 clamped to 104, the hand centred (left0 10.7), the
    // held card centred on its slot, every left clamped to 368 - 176.4.
    const restW = 210 * 0.66, upW = 210 * 0.84;
    const step = 104.0;
    const left0 = (368 - (restW + 2 * step)) / 2;
    const max = 368 - upW;
    final lefts = [
      left0.clamp(0.0, max),
      (left0 + step - (upW - restW) / 2).clamp(0.0, max),
      (left0 + 2 * step).clamp(0.0, max),
    ];
    for (var i = 0; i < 3; i++) {
      final slot = tester.widget<AnimatedPositioned>(
        find.byKey(ValueKey('hand_slot_$i')),
      );
      expect(slot.left, closeTo(lefts[i], 0.01), reason: 'card $i left');
      expect(slot.bottom, i == 1 ? 24 : 0, reason: 'card $i rise');
      final size = tester.getSize(find.byKey(keys[i]));
      expect(
        size.width,
        closeTo(i == 1 ? upW : restW, 0.01),
        reason: 'card $i size',
      );
      final turn = tester.widget<Transform>(
        find
            .ancestor(of: find.byKey(keys[i]), matching: find.byType(Transform))
            .first,
      );
      // The lean: (i - 1) x 0.11, a quarter of it for the card held.
      final angle = (i - 1) * 0.11 * (i == 1 ? 0.25 : 1);
      expect(
        turn.transform.entry(1, 0),
        closeTo(Matrix4.rotationZ(angle).entry(1, 0), 1e-9),
        reason: 'card $i lean',
      );
    }
    // Drawn left to right, the held card last.
    final stack = tester.widget<Stack>(
      find
          .ancestor(
            of: find.byKey(const ValueKey('hand_slot_0')),
            matching: find.byType(Stack),
          )
          .first,
    );
    expect(
      [for (final c in stack.children) (c.key as ValueKey).value],
      ['hand_slot_0', 'hand_slot_2', 'hand_slot_1'],
    );
  });
}
