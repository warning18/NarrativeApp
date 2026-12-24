// The Tower's tap hurries the whole turn (v2.10.460, the user's "tapping
// makes waiting short"; a player measured about 8 s from Confirm to the next
// Roll even with nine taps, 11 s tapping the greyed Roll button). A real
// Tower fight of two foes (QA's watch, support/tower_foes_turn.dart) plays
// the same hand three times from the same seed: untouched, tapping the board
// every 0.4 s, and tapping the greyed Roll/Confirm row every 0.4 s. The
// tapped turns end far sooner, every health line reads the same, and a tap
// never presses Roll as it lights.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/fight_events.dart'
    show fightWaitsForBeats;
import 'package:narrative_data_app/screens/fight_screen.dart'
    show towerWordsOverlapFoe;
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';

import 'support/tower_foes_turn.dart';

/// Every "n / max" health line on screen, in order.
List<String> _bars() => [
      for (final e in find.byType(Text).evaluate())
        if ((e.widget as Text).data case final String t
            when RegExp(r'^\d+ / \d+$').hasMatch(t))
          t,
    ];

/// Plays one hand and returns (Confirm -> Roll lit in ms, the health lines,
/// whether Roll took a press made right as it lit).
Future<(int, List<String>, bool)> _turn(WidgetTester tester,
    {required String? tapKey}) async {
  final fight =
      await openFoesFight(tester, floor: foesPlainFloor, ambush: false);
  await fight.stepUntil((l) => !l.foesTurn && l.rollEnabled, 'Roll');
  await tester.tap(fight.rollButton.first);
  await tester.pump();
  await fight.stepUntil((l) => l.decision, 'Reroll and Confirm');
  await tester.tap(fight.confirmButton.first);
  await tester.pump();
  var ms = 0, lastTap = -1000;
  for (; ms < 30000; ms += 50) {
    final l = fight.look();
    if (!l.foesTurn && l.rollEnabled && ms > 200) break;
    // Every 0.4 s: the last tap is always inside the 0.45 s guard when Roll
    // lights, so the press after it tests the carry-over.
    if (tapKey != null && ms - lastTap >= 400) {
      // The board's layer, whichever is up; or the greyed row.
      final keys = tapKey == 'board'
          ? ['tower_tap_skip', 'foe_turn_skip', 'foe_dice_tray']
          : [tapKey, 'foe_dice_tray'];
      for (final k in keys) {
        final f = find.byKey(Key(k));
        if (f.evaluate().isNotEmpty && fight.reachable(f.first) ||
            (f.evaluate().isNotEmpty && k == 'fight_grey_row')) {
          await tester.tap(f.first, warnIfMissed: false);
          lastTap = ms;
          break;
        }
      }
    }
    await tester.pump(const Duration(milliseconds: 50));
  }
  // A press the moment Roll lights, right after a hurrying tap: ignored.
  var carried = false;
  if (tapKey != null) {
    await tester.tap(fight.rollButton.first, warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 50));
    carried = fight.look().inAir;
  }
  await tester.pump(const Duration(milliseconds: 600));
  final bars = _bars();
  await closeFoesApp(tester);
  return (ms, bars, carried);
}

void main() {
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
    fightWaitsForBeats = true;
  });
  tearDown(() {
    fightWaitsForBeats = false;
    towerWordsOverlapFoe = true;
  });

  testWidgets(
      'a tap hurries the foes\' turn; the same blows; never a carried press',
      (tester) async {
    final calm = await _turn(tester, tapKey: null);
    final board = await _turn(tester, tapKey: 'board');
    final grey = await _turn(tester, tapKey: 'fight_grey_row');
    final report = 'untouched ${calm.$1} ms, board taps ${board.$1} ms, '
        'grey row taps ${grey.$1} ms';
    expect(calm.$1, greaterThan(10000), reason: report);
    expect(board.$1, lessThan(5000), reason: report);
    expect(grey.$1, lessThan(5000), reason: report);
    expect(board.$2, calm.$2, reason: 'the same blows: $report');
    expect(grey.$2, calm.$2, reason: 'the same blows: $report');
    expect(board.$3, isFalse, reason: 'a press right after a tap is ignored');
    expect(grey.$3, isFalse, reason: 'a press right after a tap is ignored');
  }, timeout: const Timeout(Duration(minutes: 4)));

  testWidgets(
      'untouched, the first foe starts while the party\'s words finish: '
      'sooner, the same blows', (tester) async {
    // The words still play in full (nothing clears them); only the wait for
    // them before the first foe goes. Two rounds, so one has effect words.
    Future<(int, List<String>)> twoTurns() async {
      final a = await _turn(tester, tapKey: null);
      return (a.$1, a.$2);
    }

    towerWordsOverlapFoe = false;
    final before = await twoTurns();
    towerWordsOverlapFoe = true;
    final after = await twoTurns();
    final report = 'waiting for the words ${before.$1} ms, overlapping '
        '${after.$1} ms';
    expect(after.$1, lessThanOrEqualTo(before.$1), reason: report);
    expect(after.$2, before.$2, reason: 'the same blows: $report');
  }, timeout: const Timeout(Duration(minutes: 3)));
}
