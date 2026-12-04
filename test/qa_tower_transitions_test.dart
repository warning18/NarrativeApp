// QA: the Tower's transitions in the real app (docs/qa/tower-transitions-
// 2.10.113.md). Only with QA_TRANS=<folder>: a seeded climb per calling, one
// JSONL of taps (kind, screens, ms) per calling. QA_TRANS_CALLINGS (comma
// list, default all five), QA_TRANS_SEED (default 7), QA_TRANS_FLOORS
// (default 30), QA_TRANS_AUTOROLL=1 ("Roll for me": TowerRun.autoFirstRoll), QA_TRANS_FAST=1 (fast rounds on), QA_TRANS_FIGHT=1 (only the fight left and resumed). One
// calling a process (a second climb in a process stalls). The driver is test/support/tower_transitions.dart.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'support/tower_transitions.dart';

void main() {
  final out = Platform.environment['QA_TRANS'];
  if (out == null || out.isEmpty) {
    test('the Tower transitions run only with QA_TRANS', () {});
    return;
  }
  final callings = (Platform.environment['QA_TRANS_CALLINGS'] ??
          'warrior,mage,rogue,cleric,ranger')
      .split(',');
  final seed = int.parse(Platform.environment['QA_TRANS_SEED'] ?? '7');
  final floors = int.parse(Platform.environment['QA_TRANS_FLOORS'] ?? '30');
  final auto = Platform.environment['QA_TRANS_AUTOROLL'] == '1';
  final fastOn = Platform.environment['QA_TRANS_FAST'] == '1';
  final start = int.parse(Platform.environment['QA_TRANS_START'] ?? '1');
  Directory(out).createSync(recursive: true);
  // A fight left by the back button on its first roll, and Continue after.
  final fightOnly = Platform.environment['QA_TRANS_FIGHT'] == '1';
  if (fightOnly) {
    testWidgets('a fight left and resumed (seed $seed)', (tester) async {
      final log = await playTransitions(tester,
          calling: 'warrior', seed: seed, maxFloors: 1, resumeFight: true);
      log.write('$out/fight-resume.jsonl');
    }, timeout: const Timeout(Duration(minutes: 10)));
    return;
  }
  // One calling a process: a second climb in the same process finds the
  // Tower's tables still loading ("Still gathering the pages").
  for (final calling in callings) {
    testWidgets('a $calling climbs the Tower (seed $seed)', (tester) async {
      final log = await playTransitions(tester,
          calling: calling,
          seed: seed,
          maxFloors: floors,
          startFloor: start,
          autoRoll: auto,
          fast: fastOn);
      log.write('$out/$calling-from$start.jsonl');
      File('$out/$calling-from$start.txt')
          .writeAsStringSync('${log.notes.join('\n')}\n${log.ended}\n');
    }, timeout: const Timeout(Duration(minutes: 40)));
  }
}
