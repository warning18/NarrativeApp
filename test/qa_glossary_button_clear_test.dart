// QA guard (561, 30 December 2026): the round (i) that opens the effects
// glossary stands on no word of the page. On a giant's page the plate is at the
// top right, under it: it hid half of "The Buried Watcher"; further left, on a
// small phone with large text, it lay on "Profondeur 18".
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/fight_screen.dart'
    show simpleFightPage;
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';

import 'support/fight_stills.dart';
import 'support/fonts.dart';

void main() {
  final was = simpleFightPage;
  setUpAll(loadAppFonts);
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
    simpleFightPage = true;
  });
  tearDown(() => simpleFightPage = was);

  for (final (lang, size, text, bars) in [
    (AppLanguage.en, const Size(384, 832), 1.0, (41.0, 48.0)),
    (AppLanguage.fr, const Size(360, 640), 1.3, (24.0, 48.0)),
  ]) {
    for (final (id, floor, descent) in [
      ('inquisition_legate', 10, false),
      ('tower_lantern_giant', 15, false),
      ('claimant_morrow', 20, false),
      ('tower_banner_shroud', 25, false),
      ('void_sovereign', 30, false),
      ('descent_waking_finger', 18, true),
      ('angel_sentinel', 24, false),
    ]) {
      testWidgets('${lang.name} $id: the (i) stands on no word',
          (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = text;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await openStill(
            tester,
            Still('i', (_) async {},
                floor: floor,
                descent: descent,
                descentRun: descent,
                faces: [attack()],
                foes: [(id, foe(id, health: 90))]),
            lang,
            '',
            size: size,
            bars: bars);
        // The drawn round, 9 dp inside the box that takes the tap.
        final button = tester
            .getRect(find.byKey(const Key('fight_glossary_button')))
            .deflate(9);
        final under = <String>[];
        for (final e in find.byType(RichText).evaluate()) {
          // Its own sign is an icon (a letter of the icons' font).
          if (e.findAncestorWidgetOfExactType<InkResponse>()?.key ==
              const Key('fight_glossary_button')) {
            continue;
          }
          // The words themselves, not the row they stand in.
          final said = e.renderObject! as RenderParagraph;
          final words = said.text.toPlainText();
          for (final b in said.getBoxesForSelection(
              TextSelection(baseOffset: 0, extentOffset: words.length))) {
            final i =
                MatrixUtils.transformRect(said.getTransformTo(null), b.toRect())
                    .intersect(button);
            if (i.width > 1 && i.height > 1) under.add(words);
          }
        }
        expect(under, isEmpty, reason: 'under the (i)');
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 5));
      });
    }
  }
}
