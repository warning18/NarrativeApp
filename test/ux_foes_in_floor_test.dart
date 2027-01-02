// The foes stand inside the floor, not on the far line where it meets the
// wall (the user's note of 2 January 2027: on the new plates they looked
// pasted on the wall), and every figure has a contact shadow on the ground.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/fight_screen.dart'
    show simpleFightPage;
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/widgets/fight_backdrop.dart';

import 'support/fight_stills.dart';
import 'support/fonts.dart';

void main() {
  setUpAll(loadAppFonts);
  for (final size in const [Size(360, 640), Size(384, 832)]) {
    for (final floor in [1, 12, 22]) {
      testWidgets(
          '${size.width.round()}x${size.height.round()} floor $floor: '
          'feet inside the floor, shadows on the ground', (tester) async {
        rootBundle.clear();
        InkSprites.reset();
        final was = simpleFightPage;
        simpleFightPage = true;
        addTearDown(() => simpleFightPage = was);
        const ids = ['street_bandit', 'harbor_rat', 'demon_imp'];
        final scene = await openStill(
            tester,
            Still('feet', (_) async {},
                floor: floor,
                runRules: 39,
                faces: [attack()],
                foes: [for (final id in ids) (id, foe(id, health: 60))]),
            AppLanguage.fr,
            '',
            size: size);
        await scene.tick(10);
        // The plate's far floor line, in the page's frame.
        final backdrop = find.byWidgetPredicate(
            (w) => w is FightBackdrop && w.plateFloorY != null);
        expect(backdrop, findsOneWidget, reason: 'a new plate, fitted');
        final origin = tester.getTopLeft(backdrop);
        final wall =
            origin.dy + tester.widget<FightBackdrop>(backdrop).plateFloorY!;
        final hero = tester.getRect(find.byKey(const Key('simple_hero')));
        final feet = [
          for (final e in find
              .byWidgetPredicate((w) =>
                  w.key is ValueKey<String> &&
                  (w.key! as ValueKey<String>).value.startsWith('simple_foe_'))
              .evaluate())
            tester.getRect(find.byWidget(e.widget)).bottom
        ];
        expect(feet, hasLength(3));
        for (final y in feet) {
          // At least a tenth of the way from the wall's foot to the hero's.
          expect(y - wall, greaterThan((hero.bottom - wall) * .1),
              reason: 'feet $y on the wall line $wall (hero ${hero.bottom})');
        }
        expect(find.byKey(const Key('fight_contact_shadow')),
            findsAtLeastNWidgets(4),
            reason: 'a shadow under each foe and the hero');
      });
    }
  }
}
