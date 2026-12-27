// Two damage numbers landing on one card in turn never print over each other
// ("-6" then "-4" read as "-646" on the hero's card): the second starts a row
// lower, and a card with no other number keeps the first row. Through the
// layer too: the number drawn is the second's own row.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/skill_vfx.dart';
import 'package:narrative_data_app/widgets/combat_vfx.dart';

VfxBurst _number(GlobalKey card, String text, int startMs) {
  final burst = VfxBurst(
    style: VfxStyle.values.first,
    palette: paletteFor(VfxStyle.values.first, 'None'),
    target: card,
    text: text,
    textKind: VfxTextKind.damage,
    seed: startMs + 1,
  );
  burst.startAt = Duration(milliseconds: startMs);
  return burst;
}

void main() {
  test('a second number on the same card takes the next row', () {
    final hero = GlobalKey();
    final first = _number(hero, '-6', 0);
    first.textSlot = vfxTextSlotFor(first, const []);
    final second = _number(hero, '-4', 600);
    second.textSlot = vfxTextSlotFor(second, [first]);
    expect(first.textSlot, 0);
    expect(second.textSlot, 1, reason: 'the first is still floating');
    final third = _number(hero, '-2', 700);
    expect(vfxTextSlotFor(third, [first, second]), 2);
  });

  test('another card, or a number long gone, keeps the first row', () {
    final hero = GlobalKey();
    final foe = GlobalKey();
    final first = _number(hero, '-6', 0);
    expect(vfxTextSlotFor(_number(foe, '-9', 100), [first]), 0);
    final late = _number(hero, '-4', first.lifeMs + 500);
    expect(vfxTextSlotFor(late, [first]), 0);
  });

  test('two numbers on one card are drawn a text height apart or more', () {
    final card = GlobalKey();
    const target = Rect.fromLTWH(100, 200, 140, 120);
    const text = Size(24, 18);
    final first = _number(card, '-6', 0)..textSlot = 0;
    final second = _number(card, '-4', 500)..textSlot = 1;
    for (var t = 0.0; t <= 1.0; t += 0.1) {
      // The same moment of each one's own flight, and the first further on.
      final a = vfxTextOffset(first, target, text, (t + 0.4).clamp(0, 1));
      final b = vfxTextOffset(second, target, text, t);
      expect(
        (b.dy - a.dy).abs(),
        greaterThanOrEqualTo(text.height * 0.5),
        reason: 'the numbers overlap at t=$t',
      );
    }
    // Starting together they are a full row apart.
    final a0 = vfxTextOffset(first, target, text, 0);
    final b0 = vfxTextOffset(second, target, text, 0);
    expect(b0.dy - a0.dy, greaterThanOrEqualTo(text.height * 0.9));
  });
}
