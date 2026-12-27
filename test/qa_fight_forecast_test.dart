// QA guard (third pass on the new fight page, 24 December 2026): the health
// the hero's plate says will be left ("30 -> 27") is the health that is left
// when the round is over: for a strike, and for a face that heals or guards.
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

  for (final (name, face) in [
    ('a strike', attack()),
    ('a heal', const {'faceName': 'Heal', 'type': 'Heal', 'value': 4}),
    ('a guard', const {'faceName': 'Guard', 'type': 'Defend', 'value': 1}),
  ]) {
    testWidgets('$name: the hero ends the round with the health foretold', (
      tester,
    ) async {
      final scene = await openStill(
        tester,
        Still(
          'forecast',
          (_) async {},
          faces: [face],
          foes: [('white_soldier', foe('white_soldier', health: 200))],
          session: const {'maxHealth': 60, 'currentHealth': 30},
        ),
        AppLanguage.en,
        '',
      );
      await scene.roll();
      // "30", an arrow and "27"; or "30/60" when nothing is to change.
      final plate = keyed((k) => k.startsWith('party_slot_'));
      final numbers = [
        for (final e
            in find
                .descendant(of: plate, matching: find.byType(Text))
                .evaluate())
          if (RegExp(r'^\d+(/\d+)?$').firstMatch((e.widget as Text).data ?? '')
              case final m?)
            int.parse(m[0]!.split('/').first),
      ];
      final said = numbers.length > 1 ? numbers[1] : numbers.first;
      int health() => int.parse(scene.now['hero']!.split('/').first);
      final before = health();
      await scene.confirm();
      await scene.until(() => scene.page.canRoll);
      // ignore: avoid_print
      print(
        '$name: $before, foretold $said ($numbers), left ${health()}, '
        'hits ${[for (final h in scene.hits) '${h.target} ${h.amount}']}',
      );
      expect(said, health(), reason: 'the plate foretold $said from $before');
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
    });
  }
}
