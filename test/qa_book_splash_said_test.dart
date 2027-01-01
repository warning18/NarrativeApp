// QA guard (2.10.556, the hero's book): a skill's page, opened from its face by
// a double tap, says what its blow does to the foes beside its target ("To
// other foes 8"). The first book page dropped the line the old pop-in had.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/l10n/app_strings.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';

import 'support/fonts.dart';
import 'support/tower_panel.dart';
import 'support/tower_screens_152.dart';

void main() {
  testWidgets('a volley\'s page says what the other foes take', (tester) async {
    // The first of a ranger's climbs with a volley on its die, past the floors
    // where the die fills with skills (which climb it is moves with the rules).
    bool volley(TowerRun r) => towerHeroOf(r, data152)
        .diceSkillAssignments
        .values
        .any((id) => '${(data152.skills[id] as Map?)?['description']}'
            .contains('falls on every enemy'));
    TowerRun? run;
    for (var seed = 1; seed <= 40 && run == null; seed++) {
      playTowerRun(
        seed: seed,
        data: data152,
        professionId: 'ranger',
        progress: towerAllUnlocked,
        events: towerEventsLive,
        rules: towerRulesLive,
        choice: (r) {
          if (run == null && r.floor >= 17 && !r.atPouchStep && volley(r)) {
            run = r;
          }
          return towerBotChoice(r, clans: data152.clans);
        },
      );
    }
    expect(run, isNotNull, reason: 'no volley on a die from floor 17 on');

    await tester.runAsync(loadAppFonts);
    rootBundle.clear();
    InkSprites.reset();
    var volleys = 0;
    for (var face = 0; face < 6; face++) {
      final rig = Rig152(tester, '', AppLanguage.en);
      await rig.boot(runPrefs152(run!), size: const Size(384, 1600));
      await rig.openTower();
      await rig.settle(4);
      await openTowerTab(tester, 'dice');
      final at = find.byKey(Key('tower_die_face_$face'));
      await tester.tap(at.first);
      await tester.pump(const Duration(milliseconds: 60));
      await tester.tap(at.first);
      await rig.settle(6);
      final said = [
        for (final e in find.byType(RichText).evaluate())
          (e.widget as RichText).text.toPlainText(),
      ];
      if (!said.any((t) => t.contains('falls on every enemy'))) continue;
      volleys++;
      expect(
        said,
        contains(trFor(AppLanguage.en, 'splash_label')),
        reason: said.join(' | '),
      );
    }
    expect(volleys, greaterThan(0), reason: 'no volley on the die: $volleys');
  });
}
