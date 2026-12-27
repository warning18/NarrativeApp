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
import 'package:narrative_data_app/screens/tower/tower_sky_overlay.dart'
    show TowerSkyOverlay;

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
  // (floor, giant?) : floors 15 and 20 are a sandstorm (a climb of rules 13: the
  // weather lasts five floors, v2.10.495); 21 is snow.
  for (final (floor, giant) in [
    (15, true),
    (20, true),
    (21, true),
    (15, false),
    (21, false),
  ]) {
    for (final calling in ['warrior', 'mage']) {
      testWidgets(
        '${giant ? "giant" : "ordinary"} floor $floor $calling: the weather '
        'is one layer set behind the page\'s words and buttons',
        (tester) async {
          await tester.runAsync(loadAppFonts);
          rootBundle.clear();
          InkSprites.reset();
          final was = simpleFightPage;
          simpleFightPage = true;
          addTearDown(() => simpleFightPage = was);
          final scene = await openStill(
            tester,
            Still(
              'weather',
              (_) async {},
              calling: calling,
              floor: floor,
              runRules: 13,
              faces: [attack()],
              foes: giant
                  ? [
                      (
                        'tower_lantern_giant',
                        foe('tower_lantern_giant', health: 90),
                      ),
                    ]
                  : [
                      ('street_bandit', foe('street_bandit', health: 90)),
                      ('demon_imp', foe('demon_imp', health: 90)),
                    ],
            ),
            AppLanguage.en,
            '',
            size: const Size(384, 832),
            bars: (24.0, 56.0),
          );
          await scene.roll();
          // One Tower sky at most (the page's, not the screen's besides).
          expect(
            find.byType(TowerSkyOverlay).evaluate().length,
            lessThan(2),
            reason: 'two storm layers',
          );
          final weather = keyed((k) => k == 'fight_weather');
          final storm = keyed((k) => k == 'fight_storm');
          if (floor == 15 || floor == 20) {
            expect(
              storm,
              findsOneWidget,
              reason: 'floor $floor is a sandstorm',
            );
          }
          final strip = keyed((k) => k == 'simple_strip').evaluate().isNotEmpty
              ? tester.getRect(keyed((k) => k == 'simple_strip').first).top
              : tester.getRect(keyed((k) => k == 'colossus_reroll').first).top;
          for (final layer in [weather, storm]) {
            if (layer.evaluate().isEmpty) continue;
            for (final name in [
              'party_slot_player',
              'enemy_slot_enemy_0',
              'colossus_reroll',
              'colossus_keep',
              'simple_strike_word',
              'simple_your_turn',
              'colossus_your_turn',
              'spells_button',
            ]) {
              final f = keyed((k) => k == name);
              if (f.evaluate().isEmpty) continue;
              expect(
                paintedUnder(tester, layer, f),
                isTrue,
                reason: 'the weather lies over $name',
              );
            }
            // The fury chips (the spell buttons' row).
            for (final e in keyed(
              (k) => k.startsWith('fury_chip_'),
            ).evaluate()) {
              expect(
                paintedUnder(tester, layer, find.byWidget(e.widget)),
                isTrue,
                reason: 'the weather lies over a spell button',
              );
            }
            expect(
              tester.getRect(layer.first).bottom,
              lessThanOrEqualTo(strip + 1),
              reason: 'the weather falls into the die strip',
            );
          }
        },
        timeout: const Timeout(Duration(minutes: 2)),
      );
    }
  }
}
