// QA guard (2.10.523): the flag by the fire wears the star when the fight it
// leads to is an Elite its floor plans: before that fight, and from the
// cleared floor just under it.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_doors.dart'
    show towerDoorPending;
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/screens/tower/tower_bonfire.dart'
    show towerBonfireOn;

import 'support/fonts.dart';
import 'support/tower_screens_152.dart';

void main() {
  setUpAll(loadAppFonts);
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
  });

  for (final won in [false, true]) {
    testWidgets(
      'the flag wears the star, ${won ? 'from the floor won under it' : 'before the fight'}',
      (tester) async {
        towerBonfireOn = true;
        addTearDown(() => towerBonfireOn = false);
        // An Elite and nothing else on its floor, the floor under it won with
        // nothing to choose.
        TowerRun? run;
        for (var seed = 1; seed <= 400 && run == null; seed++) {
          final start = climb152(seed);
          for (var n = 2; n <= 14 && run == null; n++) {
            final up = start.copyWith(floor: n);
            // (A fork's doors still to choose keep their page: no flag yet.)
            if (!towerFloorOf(up, data152).elite ||
                towerAmbushFloor(up) ||
                towerDoorPending(up)) {
              continue;
            }
            final under = towerAfterFight(
              start.copyWith(floor: n - 1),
              data152,
              won: true,
              healthLeft: start.health,
            );
            if (under.offer.isEmpty &&
                !under.atPouchStep &&
                !under.checkPending &&
                towerPick(under, data152, null).status ==
                    TowerStatus.climbing) {
              run = won ? under : up;
            }
          }
        }
        expect(run, isNotNull, reason: 'no such climb');
        final rig = Rig152(tester, '/tmp/qa_elite_told', AppLanguage.en);
        await rig.boot(runPrefs152(run!), size: const Size(384, 832));
        await rig.openTower();
        for (final k in ['tower_event_intro', 'tower_shortcut_decline']) {
          if (rig.has(k)) await rig.tapKey(k);
        }
        expect(
          rig.has('tower_foe_banner'),
          isTrue,
          reason: 'floor ${run.floor}: no flag, not by the fire',
        );
        expect(
          rig.has('tower_banner_mark_elite'),
          isTrue,
          reason: 'the flag says nothing of the Elite it leads to',
        );
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 5));
      },
    );
  }
}
