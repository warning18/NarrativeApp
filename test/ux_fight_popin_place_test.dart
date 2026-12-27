// A fight effect pop-in never runs off the screen (446): measured, it opens
// under its icon when the whole card fits there, over it when it fits above,
// else it stays pinned inside the screen. The seven Tower rule texts (French,
// the longest), at 360 x 640 and 320 x 640 with text x1.3, from an icon near
// the top, the middle and the bottom; and a story tip that already fits
// opens just under its icon, as it always did.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/providers/palette_provider.dart';
import 'package:narrative_data_app/theme/stitched_ink.dart';
import 'package:narrative_data_app/widgets/fight_effect_icons.dart';

import 'support/fonts.dart';

/// 446's Tower texts in French (Narrative's words), as the pop-in shows them.
const _towerTexts = <String, String>{
  'watchfire_tip_tower':
      'Chaque face qui soigne ou donne du mana, et chaque sort lancé, ajoute 1 feu\u00a0; les soins au-delà du plein en ajoutent davantage. Le feu encaisse les coups d\u2019abord, et ce qu\u2019il en reste à la fin de la manche brûle l\u2019ennemi ×2.',
  'fury_tip_tower':
      'Chaque face qui frappe en ajoute 1 dès qu\u2019elle tombe, relances comprises. Un coup reçu aussi, une fois par tour. À 5, la prochaine face offensive est un coup lourd ×2,5.',
  'block_tip_tower':
      'Ajoute 12 à votre jauge d\u2019armure. Les coups vident la jauge d\u2019abord\u00a0; elle passe d\u2019une manche à l\u2019autre, jusqu\u2019à son plafond, et disparaît à la fin du combat.',
  'face_tip_blocks_tower': 'Ajoute 12 d\u2019armure',
  'gloss_block_tower (with its impact)':
      'Ajoute 12 à la jauge d\u2019armure.\n\nRemplit la jauge d\u2019armure. Les coups la vident d\u2019abord\u00a0; elle passe d\u2019une manche à l\u2019autre, jusqu\u2019à son plafond, et disparaît à la fin du combat.',
  'gloss_defend_tower':
      'Remplit la jauge d\u2019armure de la valeur de la face.',
  'impact_block_tower': 'Ajoute 12 à la jauge d\u2019armure.',
};

void main() {
  setUpAll(loadAppFonts);

  Future<Rect> open(
    WidgetTester tester,
    Size screen,
    double scale,
    Rect anchor,
    String body,
  ) async {
    tester.view.physicalSize = screen;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    late BuildContext ctx;
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      MaterialApp(
        key: UniqueKey(),
        theme: buildAppTheme(AppPalette.stitchedInk.schemeFor(Brightness.dark)),
        home: Scaffold(
          body: Builder(
            builder: (c) {
              ctx = c;
              return const SizedBox.expand();
            },
          ),
        ),
      ),
    );
    unawaited(
      showFightEffectPopin(
        ctx,
        anchor: anchor,
        effect: FightEffect.watchfire,
        title: 'Feu de veille',
        subtitle: 'Vous',
        body: body,
        closeHint: 'Touchez pour fermer',
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    return tester.getRect(find.byKey(const Key('fight_effect_popin')));
  }

  for (final width in [360.0, 320.0]) {
    final screen = Size(width, 640);
    for (final (where, anchor) in [
      ('top', const Rect.fromLTWH(24, 110, 30, 30)),
      ('middle', const Rect.fromLTWH(24, 330, 30, 30)),
      ('bottom', const Rect.fromLTWH(24, 570, 30, 30)),
    ]) {
      testWidgets('$width x 640, x1.3, icon at the $where: every text inside', (
        tester,
      ) async {
        for (final e in _towerTexts.entries) {
          final card = await open(tester, screen, 1.3, anchor, e.value);
          expect(card.top, greaterThanOrEqualTo(0), reason: e.key);
          expect(card.bottom, lessThanOrEqualTo(640), reason: e.key);
          expect(card.right, lessThanOrEqualTo(width), reason: e.key);
          // Whole above or below the icon whenever one side holds it.
          final fitsBelow = anchor.bottom + 6 + card.height <= 630;
          final fitsAbove = anchor.top - 6 - card.height >= 10;
          if (fitsBelow) {
            expect(card.top, anchor.bottom + 6, reason: '${e.key}: below');
          } else if (fitsAbove) {
            expect(card.bottom, anchor.top - 6, reason: '${e.key}: above');
          }
        }
      });
    }
  }

  testWidgets('the longest text at the bottom opens over its icon', (
    tester,
  ) async {
    final card = await open(
      tester,
      const Size(320, 640),
      1.3,
      const Rect.fromLTWH(24, 570, 30, 30),
      _towerTexts.values.first,
    );
    expect(card.bottom, 570 - 6);
  });

  testWidgets('from the middle at x1.3, the longest text is pinned inside', (
    tester,
  ) async {
    // Too tall for either side of a mid-screen icon: kept on the screen.
    final card = await open(
      tester,
      const Size(320, 640),
      1.3,
      const Rect.fromLTWH(24, 330, 30, 30),
      _towerTexts.values.first,
    );
    expect(card.top, greaterThanOrEqualTo(10));
    expect(card.bottom, lessThanOrEqualTo(630));
  });

  testWidgets('a story tip that fits opens just under its icon, as before', (
    tester,
  ) async {
    const anchor = Rect.fromLTWH(24, 330, 30, 30);
    final card = await open(
      tester,
      const Size(360, 640),
      1.0,
      anchor,
      'Votre Feu de veille. Une face de mana ajoute 1 feu.',
    );
    expect(card.top, anchor.bottom + 6);
    expect(card.left, 16);
  });
}
