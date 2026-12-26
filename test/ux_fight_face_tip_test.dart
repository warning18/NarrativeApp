// The first tap on a die of a fight shows one short line about its face: the
// skill's name and what it does from its numbers ("Backstab: Deals 12 damage,
// Weaken for 2 turns."), and never again (v2.10.269, the user's note).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/providers/combat_settings_provider.dart';
import 'package:narrative_data_app/widgets/die_3d.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'support/fonts.dart';
import 'support/tower_screens_152.dart';
import 'support/todays_fight_page.dart';

void main() {
  pinTodaysFightPage();
  // The first tap on a die shows one line about its face (v2.10.269), once.
  testWidgets('the first tap on a die says what its face does', (tester) async {
    await tester.runAsync(loadAppFonts);
    final run = climb152(7, race: 'voidkin', calling: 'rogue', events: 0)
        .copyWith(floor: 2);
    final rig = Rig152(tester, '/tmp/facetip', AppLanguage.en);
    rig.listen();
    await rig
        .boot({...runPrefs152(run)}, size: const Size(384, 832), fightSeed: 7);
    await rig.openTower();
    await rig.tapKey('tower_fight', rounds: 14);
    final t = find.textContaining('Enter Battle');
    // The page before the fight, while there is one (gone in v2.10.522).
    if (t.evaluate().isNotEmpty) {
      await tester.ensureVisible(t.last);
      await tester.pump(const Duration(milliseconds: 200));
      await tester.tap(t.last);
    }
    await rig.settle(70);
    await tester.tap(find.textContaining('Roll Dice').last);
    await rig.settle(120);
    await tester.tap(find.byType(Die3D).first);
    await rig.settle(20);
    expect(find.byKey(const Key('fight_face_tip')), findsOneWidget);
    expect(find.textContaining('Deals'), findsOneWidget,
        reason: 'what it does, from its numbers');
    final container =
        ProviderScope.containerOf(tester.element(find.byType(Die3D).first));
    expect(container.read(faceTipSeenProvider), isTrue,
        reason: 'shown once: never again');
  });
}
