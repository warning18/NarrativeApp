// QA guard (the Tower's pop-ins, v2.10.230; the user's pick of 6 December
// 2026): arriving on an ambush floor through the real app, the banner comes
// first and the fight waits behind it: no fight screen while the banner is
// up, then the fight opens by itself, the foes first. UX's
// ux_tower_popins_test holds the banner and the event card alone, with the
// pouches and doors off; this runs the climb the game starts. The event
// card's side (before the modal, never over the pouch's cards) is held in
// qa_tower_event_over_pouch_test.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/main.dart';
import 'package:narrative_data_app/screens/fight_screen.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:narrative_data_app/widgets/tap_notice.dart'
    show noticesWaitForTap;

import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

void main() {
  // The notices close by themselves here, as before 2.10.551 (QA's choice B).
  setUp(() => noticesWaitForTap = false);
  tearDown(() => noticesWaitForTap = true);
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
  });

  testWidgets('an ambush floor: the banner first, the fight behind it',
      (tester) async {
    mockTts();
    final data = towerDataFromAssets();
    // A climb standing on the floor before an ambush, its fight won and its
    // choices made: the next step is the arrival on the ambush floor.
    TowerRun? run;
    int? floor;
    for (var seed = 1; seed < 200 && run == null; seed++) {
      final start = towerStart(
          seed: seed,
          raceId: 'human',
          professionId: 'warrior',
          data: data,
          // Rules 21: floors 2 and 3 a forced ambush (none from rules 22).
          rules: 21,
          events: 0);
      for (final f in [2, 3, 4, 5, 6]) {
        final at = start.copyWith(floor: f);
        final plan = towerFloorOf(at, data);
        if (plan.ambush && plan.kind == TowerFloorKind.fight) {
          run = at;
          floor = f;
          break;
        }
      }
    }
    expect(run, isNotNull, reason: 'no ambush floor in 200 seeds');
    SharedPreferences.setMockInitialValues({
      towerRunPrefsKey: jsonEncode(run!.toJson()),
      'tutorial_enabled': false,
    });
    usePhone(tester, const Size(412, 860));
    await tester
        .pumpWidget(ProviderScope(key: UniqueKey(), child: const MyApp()));
    Future<void> settle([int n = 6]) =>
        settleRounds(tester, rounds: n, realMs: 40);
    bool has(String k) => find.byKey(Key(k)).evaluate().isNotEmpty;
    await settle(10);
    await tester.ensureVisible(find.byKey(const Key('menu_tower')));
    await tester.tap(find.byKey(const Key('menu_tower')));
    await settle();
    await tester.tap(find.byKey(const Key('tower_continue')));
    final log = <String>[];
    var banner = 0, fightWithBanner = 0;
    var fightAt = -1;
    for (var i = 0; i < 120 && fightAt < 0; i++) {
      await tester.pump(const Duration(milliseconds: 50));
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)));
      final up = has('tower_ambush_banner');
      final fight = find.byType(FightScreen).evaluate().isNotEmpty;
      log.add('${up ? 'B' : '.'}${fight ? 'F' : '.'}'
          '${has('tower_fight') ? 't' : '.'}'
          '${has('tower_arrival_panel') ? 'a' : '.'}');
      if (up) banner++;
      if (up && fight) fightWithBanner++;
      if (fight && !up) fightAt = i;
    }
    debugPrint('floor $floor: ${log.join(' ')}');
    expect(banner, greaterThanOrEqualTo(10),
        reason: 'the ambush banner was not seen for half a second on floor '
            '$floor: ${log.join(' ')}');
    // The banner stays up while the fight's page slides over it (the user, 10
    // December: no frame of the floor's old screen between the two), so the
    // two overlap for the length of that transition and no longer.
    expect(fightWithBanner, lessThanOrEqualTo(8),
        reason: 'the banner stayed over the fight: ${log.join(' ')}');
    expect(fightAt, greaterThan(0),
        reason: 'the fight never opened after the banner: ${log.join(' ')}');
  }, timeout: const Timeout(Duration(minutes: 2)));
}
