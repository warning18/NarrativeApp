// What arrived is marked, with no sentence (the user's yes of 26 December): a
// gold dot on the Spells button and a gold tag on the spell rows that have not
// been seen; the list opens on the new row, and once it was opened the dot and
// the tags are gone for good (kept in the save).
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/providers/new_things_provider.dart';
import 'package:narrative_data_app/screens/fight_screen.dart'
    show simpleFightPage;
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';

import 'support/fight_stills.dart';
import 'support/fonts.dart';

void main() {
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
    simpleFightPage = true;
  });

  testWidgets('a Drawer on floor 7: the dot, the tag on the new row, then seen',
      (tester) async {
    await tester.runAsync(loadAppFonts);
    // The first two spells were seen on earlier floors; the third (floor 7) is new.
    await openStill(
        tester,
        Still('new', (_) async {},
            calling: 'mage',
            floor: 7,
            faces: [attack('None', 2)],
            foes: [('slum_thug', foe('slum_thug', health: 30))]),
        AppLanguage.en,
        '',
        size: const Size(384, 832),
        bars: (
          24.0,
          48.0
        ),
        prefs: {
          newThingsSeenKey: <String>[
            'spell_drawer_cold_snap',
            'spell_drawer_still_air',
          ],
        });
    expect(find.byKey(const Key('new_dot')), findsOneWidget);
    await tester.tap(find.byKey(const Key('spells_button')));
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump(const Duration(milliseconds: 700));
    // One tag, on the row that arrived; the list shows it.
    expect(find.byKey(const Key('new_tag')), findsOneWidget);
    final tag = tester.getRect(find.byKey(const Key('new_tag')));
    expect(tag.top, greaterThan(0));
    expect(tag.bottom, lessThan(832));
    expect(find.text('New'), findsOneWidget);
    // Seen: the dot is gone, and it is kept in the save.
    expect(find.byKey(const Key('new_dot')), findsNothing);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList(newThingsSeenKey), hasLength(3));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('a rogue: the (i) wears the dot, its sheet tags the starter',
      (tester) async {
    await tester.runAsync(loadAppFonts);
    await openStill(
        tester,
        Still('new', (_) async {},
            calling: 'rogue',
            floor: 1,
            faces: [attack('None', 2)],
            foes: [('slum_thug', foe('slum_thug', health: 30))]),
        AppLanguage.en,
        '',
        size: const Size(384, 832),
        bars: (24.0, 48.0));
    expect(find.byKey(const Key('new_dot')), findsOneWidget);
    await tester.tap(find.byKey(const Key('simple_core_info')));
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump(const Duration(milliseconds: 700));
    // The first starter is open on floor 1: one tag; the others wait for
    // their floors and are not new yet.
    expect(find.byKey(const Key('core_starters_sheet')), findsOneWidget);
    expect(find.byKey(const Key('new_tag')), findsOneWidget);
    expect(find.byKey(const Key('new_dot')), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });
}
