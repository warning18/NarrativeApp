// A Rime Drawer's fight lists the passives it holds above the mana row; a
// tap on one reads its sentence.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/drawer_core.dart';
import 'package:narrative_data_app/combat/drawer_rime.dart';

import 'drawer_core_harness.dart';
import 'skill_fight_harness.dart' show settle;

void main() {
  testWidgets('the Rime passives show above the mana row and read on a tap', (
    tester,
  ) async {
    drawerCoreOverride = true;
    drawerRimeOverride = true;
    drawerStartersOverride = true;
    drawerRimeSkillsOverride = {
      DrawerRimeSkill.brittle,
      DrawerRimeSkill.rimeBite,
    };
    addTearDown(() {
      drawerCoreOverride = null;
      drawerRimeOverride = null;
      drawerRimeSkillsOverride = null;
      drawerStartersOverride = null;
    });
    await enterDrawerFight(tester);
    expect(find.byKey(const Key('rime_passives')), findsOneWidget);
    expect(find.byKey(const Key('rime_passive_brittle')), findsOneWidget);
    expect(find.byKey(const Key('rime_passive_rimeBite')), findsOneWidget);
    expect(
      find.byKey(const Key('rime_passive_glassShards')),
      findsNothing,
      reason: 'only the passives held show',
    );
    expect(
      find.byKey(const Key('rime_passive_icon_brittle_16')),
      findsOneWidget,
      reason: 'Art\'s icon leads the chip',
    );
    // The Drawer's starters are three glyphs by the meter (ready / used) and
    // an (i): a tap opens one sheet naming all three.
    expect(find.byKey(const Key('starter_glyphs')), findsOneWidget);
    for (final n in ['brimmingHand', 'openVein', 'twoHands']) {
      expect(find.byKey(Key('starter_glyph_${n}_ready')), findsOneWidget);
    }
    expect(find.byKey(const Key('spells_button')), findsOneWidget);
    await tester.tap(find.byKey(const Key('starter_glyphs')));
    await settle(tester);
    expect(find.byKey(const Key('drawer_starters_sheet')), findsOneWidget);
    expect(find.textContaining('your last one this fight'), findsOneWidget);
    await tester.tapAt(const Offset(300, 100));
    await settle(tester);
    await tester.ensureVisible(find.byKey(const Key('rime_passive_brittle')));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byKey(const Key('rime_passive_brittle')));
    await settle(tester);
    expect(find.byKey(const Key('rime_passive_sheet_brittle')), findsOneWidget);
    expect(find.textContaining('takes more from every hit'), findsOneWidget);
    expect(
      find.byKey(const Key('rime_passive_icon_brittle_32')),
      findsOneWidget,
    );
  });
}
