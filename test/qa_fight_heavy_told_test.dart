// QA guard (#1920, L3 of 2.10.498): the heavy blow told on a foe's plate is
// the one that lands. The plate wrote the move's own number and the Tide,
// which grows every blow from the eighth round, was left out: a giant told at
// 14 hit for 29, and a player with seven potions died of it.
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

  Iterable<String> texts(String key) => find
      .descendant(
        of: keyed((k) => k == key).first,
        matching: find.byType(RichText),
      )
      .evaluate()
      .map((e) => (e.widget as RichText).text.toPlainText());

  for (final (name, id, floor) in [
    ('an ordinary foe', 'street_bandit', 12),
    ('a giant', 'claimant_morrow', 20),
  ]) {
    testWidgets('$name: the heavy blow told is the one that lands', (
      tester,
    ) async {
      final scene = await openStill(
        tester,
        Still(
          'heavy',
          (_) async {},
          floor: floor,
          faces: [attack('None', 1)],
          foes: [(id, foe(id, health: 4000, move: 'heavy_windup'))],
          session: const {'maxHealth': 3000, 'currentHealth': 3000},
        ),
        AppLanguage.en,
        '',
        size: const Size(384, 832),
        bars: (41, 48),
      );
      // The health shown is the health left: the first number of the plate.
      int health() => int.parse(
            RegExp(r'\d+')
                .firstMatch(
                  texts('party_slot_player')
                      .firstWhere((t) => RegExp(r'^\d').hasMatch(t)),
                )!
                .group(0)!,
          );
      final wrong = <String>[];
      var told = 0;
      for (var round = 1; round <= 12; round++) {
        await scene.roll();
        // The blow's own number is on its tile (a hammer, the number; red and
        // with no hourglass when it lands this round).
        final tile = find.descendant(
          of: keyed((k) => k == 'enemy_slot_enemy_0').first,
          matching: keyed((k) => k == 'fight_plate_next'),
        );
        final now = find
            .descendant(
              of: keyed((k) => k == 'enemy_slot_enemy_0').first,
              matching: keyed((k) => k == 'fight_plate_heavy_now'),
            )
            .evaluate()
            .isNotEmpty;
        final before = health();
        final says = now
            ? int.tryParse(
                find
                    .descendant(of: tile, matching: find.byType(Text))
                    .evaluate()
                    .map((e) => (e.widget as Text).data ?? '')
                    .firstWhere((t) => RegExp(r'^\d+$').hasMatch(t.trim()))
                    .trim(),
              )
            : null;
        await scene.confirm();
        await scene.until(() => scene.page.canRoll);
        await scene.tick(6);
        if (says == null) continue;
        told++;
        final lost = before - health();
        if (says != lost) {
          wrong.add('round $round: told $says, it took $lost');
        }
      }
      expect(told, greaterThan(4), reason: 'heavy blows told');
      expect(wrong, isEmpty, reason: wrong.join('\n'));
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
    }, timeout: const Timeout(Duration(minutes: 3)));
  }
}
