// QA guard (third pass on the new fight page, 24 December 2026): the Carver's
// Ram and Shoulder In as the page tells them. The strike it promises is the strike that lands,
// the armour on the plate falls to half, and the health the plate foretells
// once Ram is paid is the health left when the round is over. On the page of
// the Tower and on the giants'.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/carver_core.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/l10n/app_strings.dart';
import 'package:narrative_data_app/screens/fight_screen.dart'
    show simpleFightPage;
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';

import 'package:narrative_data_app/widgets/fury_meter.dart';

import 'support/fight_page_driver.dart';
import 'support/fight_stills.dart';
import 'support/fonts.dart';

/// Every number written in the plates keyed [slot] by the text keyed [key]
/// and, past an arrow, beside it.
List<int> _numbers(WidgetTester tester, String slot, String key) {
  final text = find.descendant(
    of: keyed((k) => k.startsWith(slot)),
    matching: keyed((k) => k == key),
  );
  if (text.evaluate().isEmpty) return const [];
  final rows = find.ancestor(
    of: text.first,
    matching: find.descendant(
      of: keyed((k) => k.startsWith(slot)),
      matching: find.byType(Row),
    ),
  );
  // At rest the health is one text with no row of its own.
  final row = rows.evaluate().isEmpty ? text.first : rows.first;
  return [
    for (final e
        in find
            .descendant(of: row, matching: find.byType(Text), matchRoot: true)
            .evaluate())
      if (!((e.widget as Text).data ?? '').startsWith('\u2212') &&
          !((e.widget as Text).data ?? '').startsWith('+'))
        for (final m in RegExp(r'\d+').allMatches((e.widget as Text).data!))
          int.parse(m[0]!),
  ];
}

void main() {
  final was = simpleFightPage;
  setUpAll(loadAppFonts);
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
    simpleFightPage = true;
  });
  tearDown(() => simpleFightPage = was);

  const pages = [
    ('the Tower\'s page', 17, 'white_soldier'),
    ('the giants\' page', 20, 'claimant_morrow'),
  ];
  for (final (page, floor, id, art) in [
    for (final (page, floor, id) in pages)
      for (final art in ['ram', 'shoulderIn']) (page, floor, id, art),
  ]) {
    testWidgets('$page: $art does what it says', (tester) async {
      final scene = await openStill(
        tester,
        Still(
          'ram',
          (_) async {},
          faces: [attack()],
          armourMeter: true,
          floor: floor,
          foes: [
            (id, foe(id, health: 400, also: const {'damage': 15})),
          ],
          session: const {
            'maxHealth': 200,
            'currentHealth': 200,
            'equippedItemIds': ['shield_t10', 'shield_t8', 'shield_t9'],
          },
        ),
        AppLanguage.en,
        '',
      );
      final chip = keyed((k) => k == 'fury_chip_$art');
      bool ready() =>
          chip.evaluate().isNotEmpty &&
          (chip.evaluate().first.widget as FuryChip).enabled;
      var played = false;
      for (var round = 0; round < 8 && !played; round++) {
        await scene.roll();
        played = ready();
        if (played) await scene.page.press(chip);
        await scene.tick(6);
        final armour = _numbers(tester, 'party_slot_', 'fight_plate_armour');
        final health = _numbers(tester, 'party_slot_', 'fight_plate_hp');
        final foe = _numbers(tester, 'enemy_slot_', 'fight_plate_hp');
        // "23 -> 6": told only when the blows will change it.
        final after = keyed((k) => k == 'fight_plate_armour_after');
        final armourSaid = after.evaluate().isEmpty
            ? null
            : int.parse((after.evaluate().first.widget as Text).data!);
        final hitsBefore = scene.hits.length;
        await scene.confirm();
        await scene.until(() => scene.page.canRoll);
        await scene.tick(6);
        if (!played) continue;
        final landed = scene.hits
            .skip(hitsBefore)
            .where((h) => h.target.isFoe)
            .fold(0, (a, h) => a + h.amount);
        final left = int.parse(scene.now['hero']!.split('/').first);
        final armourLeft = _numbers(
          tester,
          'party_slot_',
          'fight_plate_armour',
        ).first;
        // ignore: avoid_print
        print(
          '$page, $art: armour $armour then $armourLeft, health $health then '
          '$left, foe $foe, landed $landed',
        );
        final said = {
          'the strike': foe[0] - foe[1],
          'the health left': health[1],
          'the armour left': armourSaid ?? armour.first,
        };
        if (art == 'ram') {
          expect(
            armourLeft,
            lessThanOrEqualTo(armour.first ~/ 2),
            reason: 'the meter halves',
          );
        }
        expect(said, {
          'the strike': landed,
          'the health left': left,
          'the armour left': armourLeft,
        });
      }
      expect(played, isTrue, reason: '$art was never lit');
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
    });
  }

  for (final (page, floor, id) in pages) {
    testWidgets('$page: with no armour left Ram says why and costs nothing', (
      tester,
    ) async {
      final scene = await openStill(
        tester,
        Still(
          'no-ram',
          (_) async {},
          faces: [attack()],
          armourMeter: true,
          floor: floor,
          foes: [
            (id, foe(id, health: 400, also: const {'damage': 24})),
          ],
          session: const {
            'maxHealth': 400,
            'currentHealth': 400,
            'equippedItemIds': ['shield_t8'],
          },
        ),
        AppLanguage.en,
        '',
      );
      final chip = keyed((k) => k == 'fury_chip_ram');
      int fury() => carverFuryApi!.fury();
      for (var round = 0; round < 8; round++) {
        await scene.roll();
        if (fury() >= 4) break;
        await scene.confirm();
        await scene.until(() => scene.page.canRoll);
      }
      expect(
        _numbers(tester, 'party_slot_', 'fight_plate_armour').first,
        0,
        reason: 'the blows emptied the meter',
      );
      final before = fury();
      expect(before, greaterThanOrEqualTo(4));
      expect(
        (chip.evaluate().first.widget as FuryChip).enabled,
        isFalse,
        reason: 'Ram is dimmed',
      );
      await scene.page.press(chip);
      await scene.tick(8);
      expect(
        find.text(trFor(AppLanguage.en, 'bastion_dud_ram')),
        findsOneWidget,
        reason: 'a tap says why',
      );
      expect(fury(), before, reason: 'no Fury is spent');
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
    });
  }
}
