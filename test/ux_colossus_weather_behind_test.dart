// The giants' page: the weather lies over the giant and its picture, behind
// the plates, the hero, the gauge and the buttons (the user, 25 Dec 2026: the
// sandstorm's streaks ran over the health bars, the word under the die and
// the spell buttons). As on the ordinary page, where it is under them.
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/fight_screen.dart'
    show simpleFightPage;
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';

import 'support/fight_page_driver.dart';
import 'support/fight_stills.dart';
import 'support/fonts.dart';

/// Whether [a] is painted before (under) [b]: in their nearest common Stack,
/// the child holding [a] comes first.
bool paintedUnder(WidgetTester tester, Finder a, Finder b) {
  final ea = tester.element(a.first), eb = tester.element(b.first);
  final chainA = <Element>[ea];
  ea.visitAncestorElements((e) {
    chainA.add(e);
    return true;
  });
  Element? stack;
  eb.visitAncestorElements((e) {
    if (e.widget is Stack && chainA.contains(e)) {
      stack = e;
      return false;
    }
    return true;
  });
  if (stack == null) return false;
  // The child of the stack holding b: the last ancestor before the stack.
  Element? holdB = eb;
  eb.visitAncestorElements((e) {
    if (identical(e, stack)) return false;
    holdB = e;
    return true;
  });
  Element? holdA = ea;
  ea.visitAncestorElements((e) {
    if (identical(e, stack)) return false;
    holdA = e;
    return true;
  });
  final kids = <Element>[];
  stack!.visitChildren(kids.add);
  return kids.indexOf(holdA!) < kids.indexOf(holdB!);
}

void main() {
  for (final calling in ['warrior', 'rogue', 'mage']) {
    testWidgets('$calling: the weather is behind the page\'s words and buttons',
        (tester) async {
      await tester.runAsync(loadAppFonts);
      rootBundle.clear();
      InkSprites.reset();
      final was = simpleFightPage;
      simpleFightPage = true;
      addTearDown(() => simpleFightPage = was);
      final scene = await openStill(
          tester,
          Still('weather', (_) async {}, calling: calling, floor: 15, faces: [
            attack()
          ], foes: [
            ('tower_lantern_giant', foe('tower_lantern_giant', health: 90))
          ]),
          AppLanguage.en,
          '',
          size: const Size(384, 832),
          bars: (24.0, 56.0));
      await scene.roll();
      final weather = keyed((k) => k == 'fight_weather');
      expect(weather, findsWidgets, reason: 'this floor has weather');
      for (final name in [
        'party_slot_player',
        'enemy_slot_enemy_0',
        'colossus_reroll',
        'colossus_keep',
        'simple_strike_word',
      ]) {
        final f = keyed((k) => k == name);
        if (f.evaluate().isEmpty) continue;
        expect(paintedUnder(tester, weather, f), isTrue,
            reason: 'the weather lies over $name');
      }
    }, timeout: const Timeout(Duration(minutes: 2)));
  }
}
