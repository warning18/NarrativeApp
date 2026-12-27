// The fight's effects read (QA's 157 skills on the new fight page): a number
// on a drawn figure sits by the head, never on the face, and several on one
// foe spread sideways; an effect brought down to its target reads at half
// size; a neighbour's share and the serpent have their sizes.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/skill_vfx.dart';
import 'package:narrative_data_app/widgets/combat_vfx.dart';
import 'package:narrative_data_app/widgets/figure_anchors.dart';
import 'package:narrative_data_app/widgets/painted_fx.dart';

VfxBurst _number(GlobalKey figure, String text, {int slot = 0}) => VfxBurst(
      style: VfxStyle.values.first,
      palette: paletteFor(VfxStyle.values.first, 'None'),
      target: figure,
      text: text,
      textKind: VfxTextKind.damage,
      seed: 7,
    )..textSlot = slot;

void main() {
  testWidgets('a number on a figure goes by its head, clear of the face', (
    tester,
  ) async {
    final foe = GlobalKey();
    final hero = GlobalKey();
    // The new page's figures: the card is the sprite itself.
    final foeCard = GlobalKey();
    final heroCard = GlobalKey();
    FigureAnchors.setCard(foe, foeCard);
    FigureAnchors.setCard(hero, heroCard);
    await tester.pumpWidget(
      MaterialApp(
        home: Stack(
          children: [
            Positioned(
              left: 200,
              top: 200,
              child: FigureAnchorMark(
                figure: foe,
                ally: false,
                child: SizedBox(key: foeCard, width: 60, height: 90),
              ),
            ),
            Positioned(
              left: 5,
              top: 400,
              child: FigureAnchorMark(
                figure: hero,
                ally: true,
                child: SizedBox(key: heroCard, width: 60, height: 90),
              ),
            ),
          ],
        ),
      ),
    );
    const text = Size(30, 20);
    // The face: the middle half of the sprite's width, its top third.
    const face = Rect.fromLTWH(215, 200, 30, 36);
    final spots = <Rect>[];
    for (var slot = 0; slot < 5; slot++) {
      for (final t in [0.0, 0.5, 1.0]) {
        final at = vfxTextOffset(
          _number(foe, '-12', slot: slot),
          Rect.zero,
          text,
          t,
        );
        final box = at & text;
        expect(box.overlaps(face), isFalse, reason: 'slot $slot at $t');
        // On the foe, from its head to its feet: never up in its plate.
        expect(
          box.top,
          greaterThanOrEqualTo(200 - text.height),
          reason: 'slot $slot at $t',
        );
        expect(box.bottom, lessThanOrEqualTo(290), reason: 'slot $slot');
        if (t == 0.0) spots.add(box);
      }
    }
    // Five blows in one (Wrath of Dawn): no number on another.
    for (var a = 0; a < spots.length; a++) {
      for (var b = a + 1; b < spots.length; b++) {
        expect(spots[a].overlaps(spots[b]), isFalse, reason: '$a on $b');
      }
    }
    // The first two stand on either side of the head.
    expect(spots[0].left, greaterThan(230));
    expect(spots[1].right, lessThan(230));
    // The hero's is beside the head too, off the face, a row lower each.
    const heroFace = Rect.fromLTWH(20, 400, 30, 36);
    final h0 = vfxTextOffset(_number(hero, '+2'), Rect.zero, text, 0);
    final h1 = vfxTextOffset(_number(hero, '+4', slot: 1), Rect.zero, text, 0);
    expect((h0 & text).overlaps(heroFace), isFalse);
    // Behind the hero when there is room; at the screen's edge, in front.
    expect(h0.dx, greaterThan(35));
    expect(h1.dy, greaterThanOrEqualTo(h0.dy + text.height));
  });

  test('a target with no drawn figure keeps the number over its card', () {
    final card = GlobalKey();
    final at = vfxTextOffset(
      _number(card, '-6'),
      const Rect.fromLTWH(100, 200, 140, 120),
      const Size(30, 20),
      0,
    );
    expect(at.dy, closeTo(200 + 36 - 10, 0.01));
  });

  test('an effect brought down to its target reads at half size', () {
    expect(paintedScaleFor(40), 1.0);
    expect(paintedScaleFor(55), 1.5);
    expect(paintedScaleFor(55 * vfxSerpentFit), 0.5);
    expect(paintedScaleFor(55 * vfxSplashScale), lessThan(paintedScaleFor(55)));
  });
}
