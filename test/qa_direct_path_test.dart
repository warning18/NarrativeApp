// QA guard (the user's direct way, 2.10.523): from a won floor to the next
// fight's Roll the old floor page ("Étage 2 sur 30", the foes' cards, its
// Fight button) never shows, nor the page before the fight; and when Roll is
// lit the hero and every foe are really painted, not only their boxes.
//
// Real app, climbs saved as a won floor leaves them (its loot still to take,
// or nothing to choose), played on by the screen's own buttons.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_events.dart';
import 'package:narrative_data_app/data/tower/tower_floors.dart'
    show TowerFloor;
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/fight_screen.dart' show FightScreen;
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/screens/tower/tower_bonfire.dart'
    show towerBonfireOn;

import 'support/fight_page_driver.dart';
import 'support/fight_painted.dart';
import 'support/fonts.dart';
import 'support/tower_screens_152.dart';

TowerFloor _floorOf(TowerRun run) => towerFloorOf(run, data152);
TowerEventView? _eventOf(TowerRun run) => towerEventOf(run, data152);

/// A floor with a fight and nothing else on it.
bool _plain(TowerRun run) {
  final floor = _floorOf(run);
  return !floor.elite &&
      !floor.elitePack &&
      !floor.ambush &&
      _eventOf(run) == null;
}

/// The first climb with one of [floors], won with half the health, that leads
/// to a floor that is [next] (no ambush: it opens its fight by itself).
/// [tested]: the floor won asks its test on the way up.
TowerRun _won(
  List<int> floors,
  bool Function(TowerRun run) next, {
  bool tested = false,
}) {
  for (var seed = 1; seed <= 300; seed++) {
    final start = climb152(seed);
    for (final floor in floors) {
      final run = towerAfterFight(
        start.copyWith(floor: floor),
        data152,
        won: true,
        healthLeft: start.health ~/ 2,
      );
      final up = start.copyWith(floor: floor + 1);
      if ((_eventOf(start.copyWith(floor: floor))?.kind ==
                  TowerEventKind.test) ==
              tested &&
          (tested || !run.checkPending) &&
          !_floorOf(up).ambush &&
          !towerAmbushFloor(up) &&
          next(up)) {
        return run;
      }
    }
  }
  throw StateError('no such floor');
}

void main() {
  setUpAll(loadAppFonts);
  setUp(() => towerBonfireOn = true);
  tearDown(() => towerBonfireOn = false);

  // One test for every case: a figure's loading begun in one test never comes
  // to the next.
  testWidgets('a won floor leads straight to the next fight, everyone drawn', (
    tester,
  ) async {
    final wrong = <String>[];
    for (final (name, floors, which) in [
      ('a plain floor next', [2, 5], _plain),
      ('an Elite next', [5, 7, 8], (TowerRun next) => _floorOf(next).elite),
      (
        'a floor with a test after its fight next',
        [1, 2, 5, 6],
        (TowerRun next) => _eventOf(next)?.kind == TowerEventKind.test,
      ),
      ('a guardian next', [4], (TowerRun next) => _eventOf(next) == null),
      ('a floor won whose test is still to roll', [1, 2], (TowerRun _) => true),
    ]) {
      rootBundle.clear();
      InkSprites.reset();
      final rig = Rig152(tester, '/tmp/qa_direct_path', AppLanguage.en);
      await rig.boot({
        ...runPrefs152(
          _won(floors, which, tested: name.contains('still to roll')),
        ),
        'tower_auto_first_roll': false,
      }, size: const Size(384, 832));
      await rig.openTower();
      bool inFight() => find.byType(FightScreen).evaluate().isNotEmpty;
      final way = <String>[];
      final old = <String>{};
      String? last;
      for (var i = 0; i < 60 && !inFight(); i++) {
        final next = [
          'tower_vica_ok',
          'tower_event_intro',
          'tower_check_tap',
          'tower_event_face',
          'tower_ambush_banner',
          'tower_shortcut_decline',
          'tower_bargain_refuse',
          'tower_place_confirm',
          'tower_stat_confirm',
          'tower_confirm',
          'tower_gear_replace_yes',
          if (last == 'tower_card_0') 'tower_take',
          'tower_card_0',
          if (last == 'tower_pouch_0') 'tower_pouch_take',
          'tower_pouch_0',
          if (last == 'tower_door_0') 'tower_door_take',
          'tower_door_0',
          'tower_fight',
          'tower_foe_banner',
        ].where(rig.has).firstOrNull;
        // Behind a sheet too; a fork's doors alone keep their page.
        if (rig.has('tower_floor_label') &&
            !(next ?? last ?? '').startsWith('tower_door')) {
          old.add('after $last');
        }
        // The flag says what it opens.
        if (next == 'tower_foe_banner') {
          await rig.settle(10);
          // (The tap before may have opened the fight already.)
          if (inFight() || !rig.has('tower_foe_banner')) continue;
          if (!rig.has('tower_foe_banner_word') ||
              !rig.has('tower_foe_banner_names')) {
            wrong.add('$name: the flag has no words after $last');
          }
        }
        if (next == null) {
          await rig.settle(4);
          continue;
        }
        way.add(last = next);
        await rig.tapKey(next, rounds: 6);
      }
      expect(inFight(), isTrue, reason: '$name: no fight after $way');
      if (old.isNotEmpty) {
        wrong.add('$name: the old floor page shows ${old.join(', ')}');
      }
      expect(
        await FightPageDriver.wait(tester, (p) => p.canRoll),
        isTrue,
        reason: '$name: Roll never came ($way)',
      );
      expect(rig.has('fight_enter_battle'), isFalse, reason: name);
      final fighters = [
        'simple_hero',
        for (final e in keyed(
          (k) => k.startsWith('simple_foe_enemy_'),
        ).evaluate())
          (e.widget.key! as ValueKey<String>).value,
      ];
      expect(fighters.length, greaterThan(1), reason: name);
      if (!await figuresLoaded(tester, fighters)) {
        wrong.add('$name: a fighter has no sprite');
      }
      final seen = await figuresPainted(tester, rig.boundary, fighters);
      for (final MapEntry(:key, :value) in seen.entries) {
        if (value < .9) wrong.add('$name: ${(value * 100).round()} % of $key');
      }
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
    }
    expect(wrong, isEmpty, reason: wrong.join('\n'));
  }, timeout: const Timeout(Duration(minutes: 4)));
}
