// The effect values in colour and bold (the user's note 24 of 9 December): a
// signed percentage reads green for a rise and red for a drop, bold, wherever
// the text is the weather's (the floor's tag, the arrival pop-in); the words
// round it stay as they are.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/screens/tower/ink/ink_kit.dart';
import 'package:narrative_data_app/widgets/effect_values.dart';

void main() {
  const base = TextStyle(color: Colors.white, fontSize: 12);

  test('each signed percentage is its own coloured bold span', () {
    final spans = effectValueSpans(
      'The rain dampens the flames (Fire −30%), water bites harder (+20%)',
      base,
    );
    final values = [
      for (final s in spans.cast<TextSpan>())
        if (s.style?.fontWeight == FontWeight.w800) s,
    ];
    expect(values.map((s) => s.text), ['−30%', '+20%']);
    expect(values[0].style!.color, effectDropColor);
    expect(values[1].style!.color, effectRiseColor);
    // The words are left plain, and nothing is lost.
    expect(
      spans.map((s) => (s as TextSpan).text).join(),
      'The rain dampens the flames (Fire −30%), water bites harder (+20%)',
    );
    expect((spans.first as TextSpan).style!.fontWeight, isNot(FontWeight.w800));
  });

  test(
    'a hyphen or a French spaced percent is a value too; a bare number is not',
    () {
      final fr = effectValueSpans('Feu −30 %, Eau +20 %', base)
          .cast<TextSpan>()
          .where((s) => s.style?.fontWeight == FontWeight.w800)
          .map((s) => s.text);
      expect(fr, ['−30 %', '+20 %']);
      final hyphen = effectValueSpans('Fire -30%', base).cast<TextSpan>();
      expect(hyphen.last.style!.color, effectDropColor);
      expect(
        effectValueSpans(
          '3 coins, +1 mark',
          base,
        ).cast<TextSpan>().where((s) => s.style?.fontWeight == FontWeight.w800),
        isEmpty,
      );
    },
  );

  testWidgets('the weather tag colours its values', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: InkTag('Rain · Fire −30% · Water +20%')),
      ),
    );
    final rich = tester.widget<RichText>(
      find.descendant(of: find.byType(InkTag), matching: find.byType(RichText)),
    );
    final spans = <TextSpan>[];
    rich.text.visitChildren((s) {
      if (s is TextSpan && s.text != null) spans.add(s);
      return true;
    });
    expect(
      spans.where((s) => s.style?.color == effectDropColor).map((s) => s.text),
      ['−30%'],
    );
    expect(
      spans.where((s) => s.style?.color == effectRiseColor).map((s) => s.text),
      ['+20%'],
    );
  });
}
