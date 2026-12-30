// QA guard (561, 30 December 2026): the round (i) that opens the effects
// glossary stands on no word of a foe's plate. On a giant's page the plate is
// at the top right, under it: it hid half of "The Buried Watcher".
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/fight_screen.dart'
    show simpleFightPage;
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';

import 'support/fight_page_driver.dart';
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

  for (final (id, floor, descent) in [
    ('inquisition_legate', 10, false),
    ('tower_lantern_giant', 15, false),
    ('claimant_morrow', 20, false),
    ('tower_banner_shroud', 25, false),
    ('void_sovereign', 30, false),
    ('descent_waking_finger', 18, true),
    ('angel_sentinel', 24, false),
  ]) {
    testWidgets('$id: the (i) stands on no word of its plate', (tester) async {
      await openStill(
          tester,
          Still('i', (_) async {},
              floor: floor,
              descent: descent,
              faces: [attack()],
              foes: [(id, foe(id, health: 90))]),
          AppLanguage.en,
          '',
          size: const Size(384, 832),
          bars: (41, 48));
      // The drawn round, 9 dp inside the box that takes the tap.
      final button = tester
          .getRect(find.byKey(const Key('fight_glossary_button')))
          .deflate(9);
      final under = <String>[];
      for (final e in find
          .descendant(
              of: keyed((k) => k.startsWith('enemy_slot_')).first,
              matching: find.byType(Text))
          .evaluate()) {
        final text = e.widget as Text;
        final box = tester.getRect(find.byElementPredicate((x) => x == e));
        // The words themselves, not the row they stand in.
        final said = TextPainter(
            text: TextSpan(
                text: text.data ?? '',
                style: DefaultTextStyle.of(e).style.merge(text.style)),
            textDirection: TextDirection.ltr)
          ..layout();
        final words = Rect.fromLTWH(box.left, box.top, said.width, box.height);
        said.dispose();
        final i = words.intersect(button);
        if (i.width > 1 && i.height > 1) under.add(text.data ?? '');
      }
      expect(under, isEmpty, reason: 'under the (i)');
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
    });
  }
}
