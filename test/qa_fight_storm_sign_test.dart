// QA: a storm's sign on the Tower's fight page is whole (QA's read of
// 2.10.566: since 2.10.563 the (i) lay over it). On a small and a tall phone,
// on an ordinary floor (one foe, then two with the page's line to aim) and on
// a giant's page: nothing lies over the sign or under it, and a tap on its
// middle is the sign's. On an ordinary floor it stands left of the (i), on
// its row.
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/climate.dart' show WeatherKind;
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/fight/fight_page_parts.dart'
    show FightFoePlate;
import 'package:narrative_data_app/screens/fight_screen.dart'
    show simpleFightPage;
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';

import 'support/fight_stills.dart';
import 'support/fonts.dart';

const _giant = 'tower_lantern_giant';

/// Where [box] is drawn on the page, scaled down or not.
Rect drawn(RenderBox box) =>
    MatrixUtils.transformRect(box.getTransformTo(null), Offset.zero & box.size);

void main() {
  final was = simpleFightPage;
  setUpAll(loadAppFonts);
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
    simpleFightPage = true;
  });
  tearDown(() => simpleFightPage = was);

  for (final size in const [Size(360, 640), Size(384, 832)]) {
    for (final (what, floor, foes) in const [
      ('one foe', 7, ['street_bandit']),
      ('two foes', 7, ['street_bandit', 'street_bandit']),
      ('a giant', 15, [_giant]),
    ]) {
      testWidgets('${size.width.round()}x${size.height.round()}, $what',
          (tester) async {
        final scene = await openStill(
            tester,
            Still('storm', (_) async {},
                floor: floor,
                runRules: 38,
                sky: WeatherKind.rain,
                skyPairs: true,
                anomaly: 'thunderstorm',
                faces: [attack()],
                foes: [for (final id in foes) (id, foe(id, health: 300))]),
            AppLanguage.fr,
            '',
            size: size);
        final sign = find.byKey(const Key('fight_anomaly_chip'));
        final info = find.byKey(const Key('fight_glossary_button'));

        void check(String when) {
          expect(sign, findsOneWidget, reason: when);
          final at = tester.getRect(sign);
          expect((Offset.zero & size).expandToInclude(at), Offset.zero & size,
              reason: '$when: on the page');
          // The circle a player sees, not the finger's room round it.
          final button = Rect.fromCenter(
              center: tester.getCenter(info), width: 30, height: 30);
          expect(at.overlaps(button), isFalse,
              reason: '$when: the sign $at, the (i) $button');
          if (!foes.contains(_giant)) {
            expect(at.right, lessThanOrEqualTo(button.left), reason: when);
            expect(at.top < button.bottom && button.top < at.bottom, isTrue,
                reason: '$when: on the row of the (i)');
          }
          for (final f in [
            find.byType(FightFoePlate),
            find.byKey(const Key('colossus_foe_name')),
          ]) {
            for (final e in f.evaluate()) {
              final box = e.renderObject! as RenderBox;
              final plate = drawn(box);
              expect(at.overlaps(plate), isFalse,
                  reason: '$when: the sign $at, a plate $plate');
            }
          }
          // No words of the page over it or under it (its own aside).
          final own = find
              .descendant(of: sign, matching: find.byType(RichText))
              .evaluate()
              .toSet();
          for (final e in find.byType(RichText).evaluate()) {
            if (own.contains(e)) continue;
            final box = e.renderObject! as RenderParagraph;
            if (!box.attached || box.text.toPlainText().trim().isEmpty) {
              continue;
            }
            final words = drawn(box);
            expect(at.overlaps(words), isFalse,
                reason: '$when: the sign $at, '
                    '"${box.text.toPlainText()}" $words');
          }
          // A tap on its middle reaches it.
          final hit = HitTestResult();
          tester.binding.hitTestInView(hit, at.center, tester.view.viewId);
          final inside = tester.renderObject(sign);
          expect(hit.path.any((h) {
            RenderObject? o =
                h.target is RenderObject ? h.target as RenderObject : null;
            for (; o != null; o = o.parent) {
              if (o == inside) return true;
            }
            return false;
          }), isTrue, reason: '$when: a tap on the sign');
        }

        // Each round of the storm, before the throw and with the throw
        // waiting (the page's line to aim is up then).
        var seen = 0;
        for (var r = 1; r <= 3; r++) {
          await scene.until(() => scene.page.canRoll);
          if (sign.evaluate().isNotEmpty) {
            check('round $r, before the throw');
            seen++;
          }
          await scene.roll();
          if (sign.evaluate().isNotEmpty) check('round $r, thrown');
          await scene.confirm();
          await scene.until(() => scene.page.canRoll || scene.won != null);
          await scene.tick(8);
        }
        expect(seen, greaterThan(0), reason: 'the storm showed its sign');
      });
    }
  }
}
