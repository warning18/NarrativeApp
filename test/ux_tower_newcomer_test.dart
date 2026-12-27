// A newcomer's first climb (2.10.445, the user's go on the board of the five
// fixes): the door says the goal; on floors 1 and 2 the fight's top row
// (momentum, rounds; the weather until its discovery) and a foe's unread die
// ("?") wait, while a big hit always shows; a player past floor 2 (or "Show
// everything") has them all; the first landing's Vica line points at the flag
// and goes when it is tapped, with no button.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/l10n/app_strings.dart' show trFor;
import 'package:narrative_data_app/screens/tower/tower_bonfire.dart';
import 'package:narrative_data_app/screens/tower/tower_discovery.dart';

import 'support/fonts.dart';
import 'support/tower_screens_152.dart';
import 'support/todays_fight_page.dart';

void main() {
  pinTodaysFightPage();
  setUp(() {
    towerDiscoveryOn = true;
    // The landing by the fire, with its flag, as on a phone.
    towerBonfireOn = true;
  });
  tearDown(() {
    towerDiscoveryOn = false;
    towerBonfireOn = false;
  });

  testWidgets('a first climb: the goal, the flag, a lighter first fight', (
    tester,
  ) async {
    await tester.runAsync(loadAppFonts);
    var rig = Rig152(tester, '/tmp/newcomer', AppLanguage.en);
    await rig.boot({'tutorial_enabled': false}, size: const Size(384, 832));
    await rig.tapKey('menu_tower', rounds: 20);
    // A first visit: the tower is all dark, so the goal is said in one
    // line above Enter (and by the picture, to a screen reader); it goes
    // once a window has been lit (the user's decision of 26 December 2026).
    expect(find.byKey(const Key('tower_door_goal')), findsOneWidget);
    expect(
      find.text('Reach the top of the Tower: 30\u00a0floors.'),
      findsOneWidget,
      reason: 'the door says the goal',
    );
    expect(
      tester.getSemantics(find.byKey(const Key('tower_lights'))).label,
      'Reach the top of the Tower: 30\u00a0floors.',
    );

    // French at 360: the sentence stays on one line, inside the page.
    rig = Rig152(tester, '/tmp/newcomer', AppLanguage.fr);
    await rig.boot({'tutorial_enabled': false}, size: const Size(360, 780));
    await rig.tapKey('menu_tower', rounds: 20);
    final goal = tester.getRect(find.byKey(const Key('tower_door_goal')));
    expect(goal.height, lessThan(26), reason: 'one line: $goal');
    expect(goal.left, greaterThanOrEqualTo(0));
    expect(goal.right, lessThanOrEqualTo(360));
    expect(find.textContaining('30\u00a0étages'), findsOneWidget);

    // The first landing: Vica points at the flag, with no OK; a tap on the
    // flag sends her away.
    rig = Rig152(tester, '/tmp/newcomer', AppLanguage.en);
    await rig.boot({
      ...runPrefs152(climb152(1, events: 0)),
      'tutorial_enabled': false,
      'tower_discovery_v1': '{"unlocked":[]}',
      'tower_inventory_hint_seen': true,
    }, size: const Size(384, 832));
    await rig.openTower();
    await rig.settle(30);
    // Vica walks to the flag before she speaks.
    await tester.pump(const Duration(seconds: 2));
    await rig.settle(10);
    final flagLine = trFor(AppLanguage.en, 'discover_flag');
    expect(find.text(flagLine), findsOneWidget, reason: 'Vica shows the flag');
    expect(rig.has('tower_vica_ok'), isFalse, reason: 'the tap is the answer');
    await tester.tap(find.byKey(const Key('tower_foe_banner')));
    await rig.settle(10);
    expect(find.text(flagLine), findsNothing, reason: 'the flag was tapped');

    // Floor 2: a first climb's fight, then a veteran's (entered from the
    // plain landing's Fight button).
    towerBonfireOn = false;
    final run = climb152(1, events: 0).copyWith(floor: 2);
    for (final veteran in [false, true]) {
      rig = Rig152(tester, '/tmp/newcomer', AppLanguage.en);
      await rig.boot(
        {
          ...runPrefs152(run),
          'tutorial_enabled': false,
          'tower_discovery_v1': veteran
              ? '{"unlocked":["stats","gear","dice","gold","marks","weather",'
                    '"kept","fast","odds"]}'
              : '{"unlocked":["stats","gear","dice","gold","weather","flag"]}',
          'tower_inventory_hint_seen': true,
          'fight_face_tip_seen': true,
        },
        size: const Size(384, 832),
        fightSeed: 3,
      );
      await rig.openTower();
      await rig.tapKey('tower_fight', rounds: 14);
      final enter = find.textContaining('Enter Battle');
      // The page before the fight, while there is one (gone in v2.10.522).
      if (enter.evaluate().isNotEmpty) {
        await tester.ensureVisible(enter.last);
        await tester.pump(const Duration(milliseconds: 200));
        await tester.tap(enter.last);
      }
      await rig.settle(80);
      final who = veteran ? 'a veteran' : 'a first climb';
      expect(
        find.byIcon(Icons.trending_up),
        veteran ? findsWidgets : findsNothing,
        reason: '$who: the momentum',
      );
      expect(
        find.byIcon(Icons.flag_outlined),
        veteran ? findsWidgets : findsNothing,
        reason: '$who: the rounds',
      );
      // Every foe's move is told in the Tower now (the user's rule of 26
      // December 2026, towerMovesAlwaysTold): no unread "?" to wait, so its
      // die shows on a first climb too (was: shown to a veteran only).
      expect(
        rig.has('foe_die_chip_enemy_0'),
        isTrue,
        reason: '$who: the foe\'s told die',
      );
      expect(rig.has('foe_windup_sign'), isFalse);
      expect(tester.takeException(), isNull);
    }
  });
}
