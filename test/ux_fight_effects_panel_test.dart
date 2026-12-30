// 562: a tap on a plate shows what acts on that fighter now. The plate and
// its panel always agree: every status the plate draws is a row of the panel,
// and the panel says "No effect" only when the plate draws none. The (i)
// opens the glossary, a row its detail, Back the list again.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/fight/fight_glossary_view.dart'
    show GlossaryScope;
import 'package:narrative_data_app/screens/fight/fight_page_parts.dart'
    show FightFoePlate;
import 'package:narrative_data_app/screens/fight_screen.dart'
    show simpleFightPage;
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';

import 'support/fight_page_driver.dart';
import 'support/fight_stills.dart';
import 'support/fonts.dart';

final _statusIcons = {
  Icons.science_outlined,
  Icons.local_fire_department,
  Icons.ac_unit,
  Icons.bolt,
  Icons.severe_cold,
  Icons.flash_off,
  Icons.trending_down,
};

int _signs(WidgetTester t, Finder within) => find
    .descendant(
        of: within,
        matching: find.byWidgetPredicate(
            (w) => w is Icon && _statusIcons.contains(w.icon)))
    .evaluate()
    .length;

void main() {
  testWidgets('the plates and their panels agree, round after round',
      (tester) async {
    await tester.runAsync(loadAppFonts);
    rootBundle.clear();
    InkSprites.reset();
    final was = simpleFightPage;
    simpleFightPage = true;
    addTearDown(() => simpleFightPage = was);
    final scene = await openStill(
        tester,
        Still('fx_agree', (_) async {}, floor: 6, faces: [
          attack('Fire'),
          attack('Ice'),
          guard,
          attack()
        ], foes: [
          ('slum_thug', foe('slum_thug', health: 900, move: 'plague_bite')),
        ], session: {
          'maxHealth': 990,
          'currentHealth': 990
        }),
        AppLanguage.en,
        '');
    Future<void> check(String slot) async {
      final plate = keyed((k) => k.startsWith(slot)).first;
      final onPlate = _signs(tester, plate);
      // The plate's own tap (as the page's QA guards call it).
      if (slot.startsWith('enemy')) {
        tester.widget<FightFoePlate>(plate).onTap!();
      } else {
        await tester.tap(plate);
      }
      await scene.tick(8);
      final panel = find.byKey(const Key('fight_effects_panel'));
      expect(panel, findsOneWidget, reason: slot);
      expect(_signs(tester, panel), greaterThanOrEqualTo(onPlate),
          reason: '$slot: every sign of the plate is a row');
      if (onPlate > 0) {
        expect(find.byKey(const Key('fight_effects_none')), findsNothing,
            reason: '$slot: never "No effect" under a sign');
      }
      Navigator.of(tester.element(panel)).pop();
      // Its fade out ends before the next tap.
      await scene.tick(24);
    }

    for (var i = 0; i < 4 && scene.won == null; i++) {
      await check('party_slot_');
      await check('enemy_slot_');
      await scene.round();
    }

    await tester.tap(find.byKey(const Key('fight_glossary_button')));
    await scene.tick(8);
    expect(find.byKey(const Key('fight_glossary')), findsOneWidget);
    final row = find.byKey(const Key('glossary_row_frenzied'));
    await tester.ensureVisible(row);
    await scene.tick(4);
    await tester.tap(row);
    await scene.tick(8);
    expect(find.byKey(const Key('glossary_detail_frenzied')), findsOneWidget);
    await tester.tap(find.byKey(const Key('glossary_back')));
    await scene.tick(8);
    expect(find.byKey(const Key('glossary_row_frenzied')), findsOneWidget,
        reason: 'Back returns to the list');
  });

  test('the glossary lists the sworn oath only, and none without one', () {
    const sworn = GlossaryScope(calling: 'mage', oath: 'mire');
    final ids = sworn.items.map((i) => i.id).toList();
    expect(ids.where((i) => i.startsWith('oath_')), ['oath_mire']);
    expect(ids, containsAll(['ink', 'brittle_page']));
    expect(ids, isNot(contains('fury')));
    const none = GlossaryScope(calling: 'mage');
    expect(none.items.where((i) => i.id.startsWith('oath_')), isEmpty);
  });

  test('in the Descent the oaths count depths', () {
    const tower = GlossaryScope(oath: 'vigil');
    const descent = GlossaryScope(oath: 'vigil', descent: true);
    expect(tower.detailKey('oath_vigil'), 'glossary_oath_vigil_detail');
    expect(
        descent.detailKey('oath_vigil'), 'glossary_oath_vigil_detail_descent');
    expect(descent.detailKey('oath_mire'), 'glossary_oath_mire_detail');
  });
}
