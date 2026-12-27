// A Frozen foe's die wears Art's crust of ice; a free one does not.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/widgets/foe_die.dart';

void main() {
  testWidgets('the die of a Frozen foe wears the ice crust', (tester) async {
    Widget glyph({required bool frozen}) => MaterialApp(
          home: Material(
            child: Center(
                child: FoeDieGlyph(face: null, size: 26, frozen: frozen)),
          ),
        );
    await tester.pumpWidget(glyph(frozen: false));
    expect(find.byKey(const Key('foe_die_ice_crust')), findsNothing);
    await tester.pumpWidget(glyph(frozen: true));
    expect(find.byKey(const Key('foe_die_ice_crust')), findsOneWidget);
  });
}
