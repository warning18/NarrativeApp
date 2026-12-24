// QA guard (the Tower in ink, v1.1004 to v2.0): a run of the real app through
// the Tower, on a small phone, draws no overflow and never gets stuck: the
// door, the floors with their real fights, the plates (one tap on the hero
// shows the sheet), the pouches and their cards, the gear step, leaving and
// the end. The climb is the one the game starts (the live rules, the rules of
// v2.10.200 on). 320 x 568 French at 1.3x text (this file) and 360 x 740
// English (qa_tower_ink_360_test).
//
// Three floors, as in the 360 and 412 files: the third deals the first Level
// Up and the new skill's face (tower_place_skill.dart). At 320 x 568 French
// 1.3x that step overflowed by 113 px until v2.10.219 (#1470: its last two
// buttons off the bottom); it scrolls now, and this run holds it.
// Pictures and traces: `QA_PLAY=<folder> flutter test
// test/qa_tower_playthrough_test.dart` (QA_PLAY_CFG=320x568:fr:1.3).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/l10n/app_locale.dart';

import 'support/tower_playthrough.dart';
import 'support/todays_fight_page.dart';

void main() {
  pinTodaysFightPage();
  testWidgets('the Tower in ink on a small phone', (tester) async {
    final play = await playTower(
      tester,
      size: const Size(320, 568),
      lang: AppLanguage.fr,
      textScale: 1.3,
      maxFloors: 3,
      seed: 5,
      fightSeed: 7,
      // Rules 16: a pouch after each floor, which these screens are about
      // (rules 17 deals the loot every third floor).
      rules: 16,
    );
    expect(play.overflows, isEmpty);
    expect(play.stuck, isEmpty);
    expectTowerStages(play, floors: 3, placeSkill: true);
    expect([
      for (final l in play.trace)
        if (l.contains('FINDING plates')) l
    ], isEmpty);
  }, timeout: const Timeout(Duration(minutes: 5)));
}
