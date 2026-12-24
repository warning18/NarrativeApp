// QA guards for the December 2026 review's rule bugs, fixed by Core, played
// through the real app as the player meets them (Core's own tests check the
// rules under them: app_edit_chosen_test, tower_heat_carte_start_test).
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_heat_carte.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/l10n/app_strings.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/screens/tower/tower_providers.dart';

import 'support/fonts.dart';
import 'support/tower_screens_152.dart';
import 'support/todays_fight_page.dart';

const _phone = Size(384, 832);

void main() {
  pinTodaysFightPage();
  setUpAll(loadAppFonts);
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
  });

  // One test for each: a second app in a test keeps the first one's state.
  for (final (chosen, prefs) in const [
    (false, <String, Object>{}),
    (true, <String, Object>{'app_mode': 'edit'}),
  ]) {
    testWidgets(
        '#1841: in a Tower fight the button that wins it is '
        '${chosen ? 'there for who turned edit mode on' : 'not there for a '
            'player who never touched the mode'}', (tester) async {
      final start = climb152(3);
      final run = start.copyWith(health: towerHeroOf(start, data152).maxHealth);
      final rig = Rig152(tester, '', AppLanguage.en);
      await rig
          .boot({...runPrefs152(run), ...prefs}, size: _phone, fightSeed: 7);
      await rig.openTower();
      await rig.settle(14);
      await rig.tapKey('tower_fight');
      final enter = find.text(trFor(AppLanguage.en, 'enter_battle_button'));
      if (enter.evaluate().isNotEmpty) {
        await tester.ensureVisible(enter.first);
        await tester.pump();
        await tester.tap(enter.first);
        await rig.settle(10);
      }
      expect(
          find.text(trFor(AppLanguage.en, 'roll_dice_button')), findsOneWidget,
          reason: 'the fight is on');
      expect(find.byTooltip(trFor(AppLanguage.en, 'edit_auto_win_tooltip')),
          chosen ? findsOneWidget : findsNothing);
      await tester.pumpWidget(const SizedBox());
      await rig.settle(2);
    });
  }

  testWidgets(
      '#1793: an à la carte Heat ticked on the Heat step is the Heat the climb '
      'plays', (tester) async {
    const picked = {TowerHeatRule.embers, TowerHeatRule.smoke};
    final rig = Rig152(tester, '', AppLanguage.en);
    await rig.boot({
      towerMarksPrefsKey: jsonEncode(const TowerProgress(
              runs: 9, wins: 4, bestFloor: 30, heatWon: towerCarteOpenHeat + 1)
          .toJson()),
    }, size: _phone);
    await rig.tapKey('menu_tower');
    await rig.tapKey('tower_climb', rounds: 14);
    await rig.tapKey('tower_heat_tab_carte');
    for (final rule in picked) {
      await rig.tapKey('tower_carte_${rule.name}');
    }
    await rig.tapKey('tower_heat_climb', rounds: 14);
    // The hero: any people, any calling.
    for (var i = 0; i < 4 && !rig.has('rp_start'); i++) {
      if (rig.has('rp_doll_choose')) await rig.tapKey('rp_doll_choose');
    }
    await rig.tapKey('rp_start', rounds: 20);
    final run = rig.container.read(towerProvider).value!.run;
    expect(run, isNotNull, reason: 'the climb has begun');
    expect(run!.heat, towerCarteHeatOf(picked),
        reason: 'the Heat played is ${run.heat}, not the one picked');
  });
}
