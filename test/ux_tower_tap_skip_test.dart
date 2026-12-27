// The Tower's tap, longer (v2.10.451, the user's "yes" of 23 December
// 2026): in a Tower or Descent fight a tap on the board also lands the
// hero's dice at once and plays the party's blows to their numbers. It
// never presses Roll, Reroll or Confirm, never changes a result and never
// skips a decision: the dice rest with their faces up before Reroll and
// Confirm come, as untouched.
//
// A real Tower fight is opened through the real app from a saved, seeded run
// (the foes' turn watch of QA, test/support/tower_foes_turn.dart) and the
// same hand is played twice from the same seed: untouched, then with a tap
// on the board's tap layer (`tower_tap_skip`) while the dice tumble and
// while the blows play.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/skill_vfx.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/widgets/combat_vfx.dart';

import 'support/tower_foes_turn.dart';

/// What one play of the hand showed, in 50 ms steps.
class _Play {
  int toFaced = 0; // Roll tapped -> the dice at rest, faces up
  int toDecision = 0; // the dice at rest -> Reroll and Confirm up
  int toFoes = 0; // Confirm tapped -> the foes' turn begins
  int skipTaps = 0;
  List<String> bars = const [];
}

final _skip = find.byKey(const Key('tower_tap_skip'));

Future<_Play> _playHand(WidgetTester tester, {required bool tapping}) async {
  final fight = await openFoesFight(
    tester,
    floor: foesPlainFloor,
    ambush: false,
  );
  final play = _Play();
  // The foes throw first; the board is then the player's.
  await fight.stepUntil((l) => !l.foesTurn && l.rollEnabled, 'Roll to tap');
  expect(_skip, findsNothing, reason: 'no tap layer while Roll waits');
  await tester.tap(fight.rollButton.first);
  await tester.pump();

  // The throw: tapped once it is in the air.
  for (var i = 0; i < 200; i++) {
    final now = fight.look();
    if (now.faced && !now.inAir) break;
    if (tapping && now.inAir && _skip.evaluate().isNotEmpty) {
      await tester.tap(_skip, warnIfMissed: false);
      play.skipTaps++;
    }
    await tester.pump(foesStep);
    play.toFaced++;
  }
  // The landing beat stays: no tap layer, and Reroll and Confirm wait for it.
  for (var i = 0; i < 200; i++) {
    final now = fight.look();
    if (now.decision) break;
    expect(
      _skip,
      findsNothing,
      reason: 'the landing beat before Reroll and Confirm is never skipped',
    );
    await tester.pump(foesStep);
    play.toDecision++;
  }
  expect(fight.look().decision, isTrue, reason: 'Reroll and Confirm came');

  await fight.confirm();
  await tester.pump();
  // The blows: tapped while they play, until the foes' turn begins.
  for (var i = 0; i < 400; i++) {
    final now = fight.look();
    if (now.foesTurn) break;
    expect(now.decision, isFalse, reason: 'a tap never brings a decision back');
    if (tapping && _skip.evaluate().isNotEmpty) {
      await tester.tap(_skip, warnIfMissed: false);
      play.skipTaps++;
    }
    await tester.pump(foesStep);
    play.toFoes++;
  }
  expect(fight.look().foesTurn, isTrue, reason: 'the foes\' turn came');
  // The foes' turn played out untouched; the bars are read once Roll is
  // back (the same moment in both plays).
  await fight.stepUntil((l) => !l.foesTurn && l.rollEnabled, 'Roll again');
  await tester.pump(const Duration(milliseconds: 600));
  play.bars = fight.page.healthLines();
  await closeFoesApp(tester);
  return play;
}

void main() {
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
  });

  testWidgets(
    'a tap lands the hero\'s dice and plays the blows to their numbers; '
    'the landing beat and the results stay',
    (tester) async {
      final calm = await _playHand(tester, tapping: false);
      final tapped = await _playHand(tester, tapping: true);
      final report =
          'untouched: faced ${calm.toFaced}, decision '
          '${calm.toDecision}, foes ${calm.toFoes}; tapped: faced '
          '${tapped.toFaced}, decision ${tapped.toDecision}, foes '
          '${tapped.toFoes} (${tapped.skipTaps} taps)';
      expect(tapped.skipTaps, greaterThan(0), reason: report);
      // The throw is cut short.
      expect(tapped.toFaced, lessThan(calm.toFaced), reason: report);
      // The beat before Reroll and Confirm is as long as untouched.
      expect(
        (tapped.toDecision - calm.toDecision).abs(),
        lessThanOrEqualTo(1),
        reason: report,
      );
      // The blows end well before they would untouched.
      expect(tapped.toFoes, lessThan(calm.toFoes - 10), reason: report);
      // The same blows: every health line reads the same.
      expect(tapped.bars, calm.bars, reason: report);
      expect(calm.bars, isNotEmpty);
    },
    timeout: const Timeout(Duration(minutes: 3)),
  );

  testWidgets(
    'the effects layer: a skip lands every blow waiting or playing now, '
    'with its number',
    (tester) async {
      final controller = CombatVfxController();
      final hero = GlobalKey(), foe = GlobalKey();
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Stack(
            children: [
              Positioned(
                left: 20,
                top: 300,
                width: 80,
                height: 80,
                child: SizedBox(key: hero),
              ),
              Positioned(
                left: 220,
                top: 100,
                width: 80,
                height: 80,
                child: SizedBox(key: foe),
              ),
              Positioned.fill(child: CombatVfxLayer(controller: controller)),
            ],
          ),
        ),
      );
      final landed = <String>[];
      controller.addCueListener(
        (c) => landed.add(c.target == foe ? 'foe' : '?'),
      );
      // Two blows: one now, one a second and a half later (the Tower's next
      // action).
      controller.play(
        style: VfxStyle.slash,
        target: foe,
        source: hero,
        text: '-4',
        textKind: VfxTextKind.damage,
      );
      controller.play(
        style: VfxStyle.slash,
        target: foe,
        source: hero,
        delayMs: 1500,
        text: '-6',
        textKind: VfxTextKind.damage,
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));
      expect(landed, isEmpty, reason: 'nothing has landed yet');
      controller.skipToImpact();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));
      expect(landed, ['foe', 'foe'], reason: 'both blows land at the tap');
      // Their numbers still play out (the beat queue waits for them).
      expect(controller.busy, isTrue);
      await tester.pump(const Duration(seconds: 2));
      expect(controller.busy, isFalse);
    },
  );
}
