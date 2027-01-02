// The first Legate (v2.10.426, tower_first_legate.dart): the floor-10 boss
// at 0.85 health until a player has gone past floor 10 once; and the new
// player's guard (no unlocks), pinned as numbers.
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_first_legate.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';

import 'support/tower_data.dart';

void main() {
  test('a new player meets the first Legate; one past floor 10 does not', () {
    expect(towerFirstLegateFor(const TowerProgress()), isTrue);
    expect(towerFirstLegateFor(const TowerProgress(bestFloor: 10)), isTrue);
    expect(towerFirstLegateFor(const TowerProgress(bestFloor: 11)), isFalse);
    expect(towerFirstLegateFor(const TowerProgress(wins: 1)), isFalse);
    expect(towerFirstLegateFor(towerAllUnlocked), isFalse);
  });

  test('only the floor-10 boss is softened, and only on such a climb', () {
    double scale(bool on, int floor, TowerFloorKind kind) =>
        towerFirstLegateScaleOf(firstLegate: on, floor: floor, kind: kind);
    expect(scale(true, 10, TowerFloorKind.boss), towerFirstLegateHealthScale);
    expect(scale(false, 10, TowerFloorKind.boss), 1.0);
    expect(scale(true, 20, TowerFloorKind.boss), 1.0);
    expect(scale(true, 5, TowerFloorKind.warden), 1.0);
    expect(scale(true, 9, TowerFloorKind.fight), 1.0);
  });

  test('the climb keeps it in its save; an old save plays as before', () {
    final run = towerStart(
            seed: 7,
            raceId: 'human',
            professionId: 'warrior',
            clanId: '',
            data: towerDataFromAssets())
        .copyWith(firstLegate: true);
    expect(TowerRun.fromJson(run.toJson()).firstLegate, isTrue);
    final old = run.toJson()..remove('firstLegate');
    expect(TowerRun.fromJson(old).firstLegate, isFalse);
  });

  test('the bot starts a new player on it, a veteran not', () {
    final data = towerDataFromAssets();
    final fresh = playTowerRun(seed: 3, data: data);
    expect(fresh.firstLegate, isTrue);
    final veteran =
        playTowerRun(seed: 3, data: data, progress: towerAllUnlocked);
    expect(veteran.firstLegate, isFalse);
  });

  // The new player's guard (Core's mechanics report, E2): a hero with no
  // unlocks, seeds 1 to 200. Re-pin on purpose, with the reason, when the
  // early Tower changes. v2.10.426, the first Legate: wall 37 → 23, top 3,
  // floors 2808 → 2932. v2.10.430, floor 21 as a slope: floors 2932 → 2930
  // (a climb past floor 21 stops a floor sooner).
  test('the new player: deaths on floor 10, wins, floors (no unlocks)', () {
    final data = towerDataFromAssets();
    var wall = 0, top = 0, floorSum = 0;
    for (var seed = 1; seed <= 200; seed++) {
      final run = playTowerRun(seed: seed, data: data);
      if (run.status == TowerStatus.dead && run.floorReached == 10) wall++;
      if (run.status == TowerStatus.won) top++;
      floorSum += run.floorReached;
    }
    // v2.10.439 (the Carver's Tower Face no longer keeps itself): was
    // 23 / 3 / 2930. v2.10.440 (the preselected face sets new skills on a
    // plain face): was 19 / 3 / 2964. v2.10.443, rules 24 (the Kindler's
    // spells, its foes 1.11): was 22 / 1 / 2969. v2.10.447 (the clans by
    // oath): was 21 / 1 / 3092. v2.10.450 (the clans' stat cards): was
    // 19 / 2 / 3109.
    expect(
        (wall: wall, top: top, floorSum: floorSum),
        // v2.10.454 (the merged skills' rules): was 19 / 1 / 3103.
        // The December review's rule fixes (#1791, #1792, #1797, #1800):
        // was 19 / 0 / 3213.
        // Rules 26 (the giants on floors 15 and 25, the old wardens as Elites of
        // 11-14 and 21-24; on 2.10.465, every average within 0.5): was 19 / 0 / 3210.
        // The giants on 2.10.474 (with #1884's five Tower fixes): was
        // 19 / 1 / 3216.
        // Rules 27 (#1854: no spell dealt to the Carver): was 21 / 1 / 3214.
        // 2.10.487 (rules 28's Empty Face; the simulator placing a skill
        // as the app's offer does): was 19 / 2 / 3300.
        // 2.10.494 (rules 29: the weather in stretches of five floors, the fight's
        // condition told before it): was
        // 19 / 5 / 3200 (on 32,000 seeds 3.57 -> 3.71 % win,
        // the simulated hero rolling the Empty Face again as a player does).
        // 2.10.506, rules 31 (#1917: no anomaly on an ordinary floor; on
        // 8,000 seeds 3.85 -> 3.62 %): was 21 / 6 / 3306.
        // The simulator plays the skills' extras (#1798): was 21 / 7 / 3327.
        // The merchant of floor 9 (#1241, tower_floor9_stall.dart): was
        // 21 / 7 / 3323.
        // 2.10.530, rules 33 (the Elite told before its fight, its XP
        // unpaid; every rank gains at least one): was 10 / 8 / 3448.
        // 2.10.538, rules 34 (the stun rule and its foes' health by calling,
        // the user's yes; on 16,000 seeds 3.95 -> 3.93 % win): was
        // 8 / 7 / 3426.
        // 2.10.543 (the simulator plays the app's fight: momentum, Echo, the
        // shield's ward, Windwalker; the user's yes of 28 December 2026; QA's OK):
        // was 10 / 5 / 3379.
        // 2.10.544 (#1978: a gear pouch holds what it says late in a climb; QA's OK): was 9 / 7 / 3488.
        // 2.10.550, rules 37 (floors 1 to 5 under a clear sky; QA's OK): was
        // 9 / 8 / 3487.
        // 2.10.561, rules 38 (the oaths; rules 37 gives the old pin exactly;
        // QA's OK): was 8 / 7 / 3486.
        // 2.10.564, rules 38's counterweight (the user's option 1; QA's OK):
        // was 8 / 14 / 3620.
        // 2.10.565, rules 39 live (the peoples' skills; QA's sign): was
        // 8 / 10 / 3477.
        // 2.10.565, the user's changes to the 25 (1 January 2027): was
        // 8 / 8 / 3451.
        // 2.10.570, rules 40 live (the goblin's machine): was
        // 7 / 8 / 3459.
        (wall: 8, top: 8, floorSum: 3546));
  });
}
