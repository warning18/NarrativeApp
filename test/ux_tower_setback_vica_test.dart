// The first fire whose flag tells a setback ("DEX 65 %", 2.10.523): Vica says
// once what it is, beside the flag, in the ability's full name ("After this
// fight, a test of Dexterity."); never again after.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_doors.dart'
    show towerDoorPending;
import 'package:narrative_data_app/data/tower/tower_one_choice.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/screens/tower/tower_bonfire.dart'
    show towerBonfireOn;
import 'package:narrative_data_app/screens/tower/tower_discovery.dart'
    show towerDiscoveryOn;

import 'support/fonts.dart';
import 'support/tower_screens_152.dart';

void main() {
  setUpAll(loadAppFonts);
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
    towerBonfireOn = true;
    towerDiscoveryOn = true;
  });
  tearDown(() {
    towerBonfireOn = false;
    towerDiscoveryOn = false;
  });

  testWidgets('Vica tells the setback once, in its full name', (tester) async {
    TowerRun? run;
    for (var seed = 1; seed < 300 && run == null; seed++) {
      for (final f in [2, 3]) {
        final r = climb152(seed).copyWith(floor: f);
        if (!towerDoorPending(r) && towerSetbackOnBanner(r, data152) != null) {
          run = r;
          break;
        }
      }
    }
    expect(run, isNotNull, reason: 'no setback floor');
    final ability = towerSetbackOnBanner(run!, data152)!.ability!;
    final rig = Rig152(tester, '/tmp/ux_setback_vica', AppLanguage.en);
    // Every earlier line known (the flag's too): the setback's is the one.
    await rig.boot({
      ...runPrefs152(run),
      'tower_discovery_v1':
          '{"unlocked":["stats","gear","dice","gold","marks","weather","kept",'
              '"odds","spells","oaths","descent","heat","facetip","flag",'
              '"foedie"]}',
      'tower_inventory_hint_seen': true,
    }, size: const Size(384, 832));
    await rig.openTower();
    await rig.settle(12);
    final full = {
      'dexterity': 'Dexterity',
      'strength': 'Strength',
      'wisdom': 'Wisdom',
    }[ability]!;
    expect(
      find.text('After this fight, a test of $full.'),
      findsOneWidget,
      reason: 'the line, once',
    );
    await rig.tapKey('tower_vica_ok');
    await rig.settle(6);
    expect(find.textContaining('After this fight'), findsNothing);

    // The same floor met again: not said again.
    await tester.pumpWidget(const SizedBox());
    await rig.openTower();
    await rig.settle(12);
    expect(
      find.textContaining('After this fight'),
      findsNothing,
      reason: 'said once only',
    );
  });
}
