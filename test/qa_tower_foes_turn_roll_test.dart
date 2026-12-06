// QA guard for the user's feedback of 5 December 2026: "during the foes' turn
// the player can still roll their die" (a Tower fight). They must not be able
// to until the foes' turn is over. Fixed by UX in v2.10.191; before the fix a
// tap on Roll while "Foes' turn" was on the board landed the foes' dice at
// once and threw the player's (on an ambush floor the foes then struck with
// the player's dice already in the air).
//
// Real Tower fights are opened through the real app from a saved, seeded run
// (live rules, seeded fight dice, the normal dice speed, the automatic first
// roll off) and watched 50 ms at a time, on what the screen shows only:
//
// - the foes' turn is on while `foe_turn_banner` is on the board (the foes'
//   dice thrown as a round begins), while a foe's die wears
//   `foe_die_acting_<foe>` (its blow being played), or while a foe's die is
//   marked done (FoeDieChip.done: the beat between two foes);
// - a hand of the player's has begun when one of their dice (`die_cube_<id>`,
//   Die3D) is in the air or shows a face, or Reroll and Confirm are up.
//
// At every step of the foes' turn the test taps the Roll button and the
// player's dice, each only when the tap reaches it: the foes' own tray
// (`foe_dice_tray`) and the tap-skip layer (`foe_turn_skip`) lie over the
// board and are never tapped, so a tap that lands the foes' dice at once or
// skips a beat (the Tower's tap-skip rule) is not what is judged here. Each
// case is played twice from the same seed, untouched and tapped: no hand may
// begin from those taps, and the foes' turn must last as long as untouched.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';

import 'support/tower_foes_turn.dart';

void main() {
  // What a test loaded stays in these caches as futures of its own zone: the
  // next test's floor screen would wait on them for ever.
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
  });

  testWidgets('1. a plain floor: no roll while the foes throw their dice',
      (tester) async {
    await guardFoesTurnRoll(
      tester,
      name: 'Plain floor, the foes\' dice as the fight begins',
      floor: foesPlainFloor,
      minBanner: 20,
      minActing: 0,
      scene: (fight, poking) async {
        await fight.watchFoesTurn(poking: poking);
        return FoesPlay(fight, 0);
      },
    );
  }, timeout: const Timeout(Duration(minutes: 3)));

  testWidgets(
      '2. a plain floor: no roll while the foes act one by one, nor '
      'while they throw the next round\'s dice', (tester) async {
    await guardFoesTurnRoll(
      tester,
      name: 'Plain floor, after Confirm (the foes act, then throw again)',
      floor: foesPlainFloor,
      minBanner: 20,
      minActing: 20,
      between: true,
      scene: (fight, poking) async {
        // Round 1 is played untouched: its throw is case 1's.
        await fight.playHand();
        final from = fight.trace.length;
        await fight.watchFoesTurn(poking: poking);
        return FoesPlay(fight, from);
      },
    );
  }, timeout: const Timeout(Duration(minutes: 3)));

  testWidgets('3. an ambush floor: no roll while the foes strike first',
      (tester) async {
    await guardFoesTurnRoll(
      tester,
      name: 'Ambush floor, the foes before the first hand',
      floor: foesAmbushFloor,
      ambush: true,
      minBanner: 20,
      minActing: 20,
      scene: (fight, poking) async {
        await fight.watchFoesTurn(poking: poking);
        return FoesPlay(fight, 0);
      },
    );
  }, timeout: const Timeout(Duration(minutes: 3)));

  testWidgets('4. fast rounds: a tap during the foes\' turn rolls nothing',
      (tester) async {
    await guardFoesTurnRoll(
      tester,
      name: 'Plain floor, fast rounds on',
      floor: foesPlainFloor,
      fast: true,
      minBanner: 20,
      minActing: 5,
      scene: (fight, poking) async {
        // The first throw, then two rounds the fast rounds play: the foes
        // act and throw again after each.
        await fight.watchFoesTurn(poking: poking, stopAtHand: false, turns: 3);
        return FoesPlay(fight, 0);
      },
    );
  }, timeout: const Timeout(Duration(minutes: 3)));

  // Seen while writing the cases above, fixed with them (v2.10.191): in the
  // beat between the dice landing and Reroll/Confirm coming up, the Roll
  // button still took a tap and that tap spent a reroll without a word.
  testWidgets(
      '5. the landing beat: Roll takes no tap as the dice land, and no reroll is spent',
      (tester) async {
    addTearDown(() => closeFoesApp(tester));
    String rerollLabel(FoesFight fight) => [
          for (final e in find
              .descendant(
                  of: fight.rerollButton.first, matching: find.byType(Text))
              .evaluate())
            (e.widget as Text).data ?? ''
        ].join();
    Future<({String label, int beat, int taps})> hand(bool poking) async {
      final fight =
          await openFoesFight(tester, floor: foesPlainFloor, ambush: false);
      await fight.stepUntil((l) => !l.foesTurn && l.rollEnabled, 'Roll to tap');
      await tester.tap(fight.rollButton.first);
      var beat = 0, taps = 0;
      for (var i = 0; i < 200 && !fight.look().decision; i++) {
        final now = fight.look();
        // The dice are down, the choice not yet up: the landing beat.
        if (now.faced && !now.inAir) {
          beat++;
          if (poking &&
              now.rollEnabled &&
              await fight.tapIfReachable(fight.rollButton)) {
            taps++;
          }
        }
        await fight.step();
      }
      expect(fight.look().decision, isTrue,
          reason: 'Reroll and Confirm never came. ${foesPicture(fight.trace)}');
      final label = rerollLabel(fight);
      await closeFoesApp(tester);
      return (label: label, beat: beat, taps: taps);
    }

    final control = await hand(false);
    expect(control.beat, greaterThanOrEqualTo(3),
        reason: 'the landing beat was not seen for 3 steps: the case would '
            'check nothing');
    final tapped = await hand(true);
    expect(tapped.taps, 0,
        reason: 'Roll took ${tapped.taps} tap(s) while the dice landed, before '
            'Reroll and Confirm came up');
    expect(tapped.label, control.label,
        reason: 'a tap on Roll while the dice landed changed the rerolls '
            'left (${tapped.taps} tap(s) went through): "${tapped.label}" '
            'against "${control.label}" untouched');
  }, timeout: const Timeout(Duration(minutes: 3)));
}
