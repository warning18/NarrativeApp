// The standing toast (a clan's gift taken) never covers a floor's main
// button nor swallows its tap, and keeps clear of the four tabs at the top:
// it floats under the header. At 360 x 640 in French with the two-line
// message, and at 412 x 860.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/providers/palette_provider.dart';
import 'package:narrative_data_app/screens/tower/tower_offer_view.dart'
    show towerStandingSnackBar;
import 'package:narrative_data_app/screens/tower/tower_pinned_actions.dart';
import 'package:narrative_data_app/theme/stitched_ink.dart';
import 'package:narrative_data_app/widgets/ink_popup.dart';

import 'support/fonts.dart';

/// Where the four tabs end on the floor page, from the screen's top (they
/// hang from under the header; measured at 360 x 640 in French: 122).
const double _tabsFoot = 130;

void main() {
  setUpAll(loadAppFonts);
  for (final size in const [Size(360, 640), Size(412, 860)]) {
    testWidgets('${size.width.toInt()} x ${size.height.toInt()}',
        (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      var fights = 0;
      late BuildContext ctx;
      await tester.pumpWidget(MaterialApp(
        theme: inkPopupNotices(
            buildAppTheme(AppPalette.stitchedInk.schemeFor(Brightness.dark)),
            pixel: 2),
        home: Scaffold(
          appBar: AppBar(title: const Text('La Tour de Cendre')),
          body: Builder(builder: (c) {
            ctx = c;
            return TowerPinnedActions(
              padding: const EdgeInsets.fromLTRB(8, 0, 16, 8),
              body: const SizedBox.expand(),
              actions: Align(
                alignment: Alignment.centerLeft,
                child: FilledButton(
                    key: const Key('fight'),
                    onPressed: () => fights++,
                    child: const Text('Combattre')),
              ),
            );
          }),
        ),
      ));
      ScaffoldMessenger.of(ctx).showSnackBar(towerStandingSnackBar(
          ctx,
          'Les Pénitents vous estiment davantage. Estime : 0 à 2\n'
          'Le Domaine de la Lanterne vous tient à l’œil. Estime : 3 à 2'));
      await tester.pumpAndSettle();
      // The card itself (the SnackBar's box also holds its margins).
      final toast = tester.getRect(find
          .descendant(
              of: find.byKey(const Key('tower_standing_toast')),
              matching: find.byType(Material))
          .first);
      final fight = tester.getRect(find.byKey(const Key('fight')));
      expect(toast.overlaps(fight), isFalse,
          reason: 'toast $toast over the button $fight');
      expect(toast.top, greaterThanOrEqualTo(_tabsFoot),
          reason: 'toast $toast over the tabs');
      await tester.tap(find.byKey(const Key('fight')));
      expect(fights, 1, reason: 'the tap reaches the button');
    });
  }
}
