// QA guard (round two of the new fight page, 24 December 2026): the health a
// spell costs when the ink is short is read whole in the list, on a narrow
// phone too. A player lost 6 health to a price that was not drawn.
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/widgets/spells_panel.dart';

import 'support/fonts.dart';

void main() {
  setUpAll(loadAppFonts);

  for (final (name, price) in [
    ('Frost Flick', '\u22126 health'),
    ('Chiquenaude de givre', '\u22126 santé'),
  ]) {
    testWidgets('"$name", $price: the price is drawn whole', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(fontFamily: 'Spectral'),
          home: Material(
            child: Center(
              child: SizedBox(
                width: 340,
                child: SpellRow(
                  name: name,
                  cost: 1,
                  color: Colors.purple,
                  enabled: true,
                  affordable: true,
                  needsLabel: 'needs 1',
                  onCast: () {},
                  onHold: (_) {},
                  onInfo: () {},
                  blood: price,
                ),
              ),
            ),
          ),
        ),
      );
      final text = tester.renderObject<RenderParagraph>(
        find.descendant(
          of: find.byKey(const Key('spell_blood_cost')),
          matching: find.byType(RichText),
        ),
      );
      expect(
        text.didExceedMaxLines,
        isFalse,
        reason:
            'cut to ${text.size.width.round()} px, needs '
            '${text.getMaxIntrinsicWidth(double.infinity).round()}',
      );
      expect(
        text.size.width,
        greaterThanOrEqualTo(text.getMaxIntrinsicWidth(double.infinity) - 1),
      );
    });
  }
}
