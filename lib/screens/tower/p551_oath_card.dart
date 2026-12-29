// Scratch (pictures only, never a PR): the oath card of Core's oaths v2
// (docs/proposals/tower-oaths-v2.md), in the print cards' family (vellum, a
// crisp dark edge, a hairline, Spectral): the gain and the cost each on its
// own line, told apart by a sign, a word and a weight, never by colour alone;
// the three steps of its growth; the clan's die.
import 'package:flutter/material.dart';

import '../../widgets/pixel_banner.dart' show ClanFlag;
import 'ink/ink_palette.dart';
import 'tower_print_card.dart' show towerPrintInk, towerPrintPaper;

TextStyle p551Type(double size,
        {Color color = towerPrintInk,
        FontWeight weight = FontWeight.w500,
        double spacing = 0,
        double height = 1.2}) =>
    TextStyle(
        fontFamily: 'Spectral',
        fontSize: size,
        fontWeight: weight,
        letterSpacing: spacing,
        height: height,
        color: color,
        decoration: TextDecoration.none);

class P551Oath {
  const P551Oath(this.clan, this.name, this.gains, this.cost, this.die);
  final String clan, name;

  /// The gain at I, II and III.
  final List<String> gains;
  final String cost, die;
}

const p551Oaths = [
  P551Oath('dominion', 'Dominion', [
    'Your Attack faces hit +1.',
    'Your Attack faces hit +2.',
    'Your Attack faces hit +3.'
  ], 'You roll twice a round, not three times.', 'Lantern die'),
  P551Oath('vigil', 'Vigil', [
    'At the start of each round, heal 2.',
    'At the start of each round, heal 3.',
    'At the start of each round, heal 4.'
  ], 'Your hits deal 1 less.', 'Vigil die'),
  P551Oath('crows', 'Crows', [
    'Your momentum builds twice as fast.',
    'Twice as fast, and kept for one hit.',
    'Twice as fast, and kept for two hits.'
  ], 'A hit you take ends your momentum.', 'Tally die'),
];

/// One line of the oath: a sign in its disc (filled for the gain, hollow for
/// the cost), the word, the sentence.
class P551OathLine extends StatelessWidget {
  const P551OathLine(
      {super.key, required this.gain, required this.text, this.size = 15});
  final bool gain;
  final String text;
  final double size;

  @override
  Widget build(BuildContext context) => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 22,
              height: 22,
              margin: const EdgeInsets.only(top: 1, right: 8),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: gain ? towerPrintInk : Colors.transparent,
                  border: Border.all(color: towerPrintInk, width: 2)),
              child: Icon(gain ? Icons.add : Icons.remove,
                  size: 16, color: gain ? towerPrintPaper : towerPrintInk),
            ),
            Expanded(
              child: Text.rich(
                  TextSpan(children: [
                    TextSpan(
                        text: gain ? 'GAIN  ' : 'COST  ',
                        style: p551Type(size - 3,
                            weight: FontWeight.w700, spacing: 1.5)),
                    TextSpan(
                        text: text,
                        style: p551Type(size,
                            weight: gain ? FontWeight.w600 : FontWeight.w400,
                            color: gain
                                ? towerPrintInk
                                : towerPrintInk.withValues(alpha: 0.85))),
                  ]),
                  softWrap: true),
            ),
          ]);
}

/// The three steps: I now, II at floor 15, III at floor 25; [level] filled.
class P551OathSteps extends StatelessWidget {
  const P551OathSteps({super.key, required this.level, this.grown = false});
  final int level;
  final bool grown;

  @override
  Widget build(BuildContext context) {
    const roman = ['I', 'II', 'III'];
    const when = ['sworn', 'floor 15', 'floor 25'];
    return Row(children: [
      for (var i = 0; i < 3; i++) ...[
        if (i > 0)
          Container(
              width: 14,
              height: 2,
              color: towerPrintInk.withValues(alpha: i < level ? 1 : 0.35)),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 4),
            decoration: BoxDecoration(
                color: i < level ? towerPrintInk : Colors.transparent,
                border: Border.all(
                    color: towerPrintInk, width: i == level - 1 ? 2.5 : 1.2),
                borderRadius: BorderRadius.circular(4)),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(roman[i],
                  style: p551Type(15,
                      weight: FontWeight.w700,
                      color: i < level ? towerPrintPaper : towerPrintInk)),
              Text(i < level && i == level - 1 && grown ? 'now' : when[i],
                  style: p551Type(11,
                      color: i < level
                          ? towerPrintPaper
                          : towerPrintInk.withValues(alpha: 0.75))),
            ]),
          ),
        ),
      ],
    ]);
  }
}

class P551OathCard extends StatelessWidget {
  const P551OathCard(
      {super.key,
      required this.oath,
      this.level = 1,
      this.picked = false,
      this.grown = false});
  final P551Oath oath;
  final int level;
  final bool picked, grown;

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
            color: towerPrintPaper,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: inkBlack, width: 3)),
        child: Container(
          margin: const EdgeInsets.all(5),
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                  color: picked ? inkGold : towerPrintInk.withValues(alpha: .5),
                  width: picked ? 2.5 : 1.2)),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(children: [
                  Container(
                      width: 44,
                      height: 44,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                          shape: BoxShape.circle, color: inkDark),
                      child: ClanFlag(factionId: oath.clan, height: 28)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('OATH',
                              style: p551Type(11,
                                  spacing: 2,
                                  color:
                                      towerPrintInk.withValues(alpha: .72))),
                          Text('Oath of the ${oath.name}',
                              style: p551Type(20, weight: FontWeight.w600)),
                        ]),
                  ),
                ]),
                const SizedBox(height: 8),
                P551OathLine(gain: true, text: oath.gains[level - 1]),
                const SizedBox(height: 6),
                P551OathLine(gain: false, text: oath.cost),
                const SizedBox(height: 10),
                P551OathSteps(level: level, grown: grown),
                const SizedBox(height: 8),
                Row(children: [
                  const Icon(Icons.casino_outlined,
                      size: 16, color: towerPrintInk),
                  const SizedBox(width: 6),
                  Text('Their die, in your bag: ${oath.die}',
                      style: p551Type(13,
                          color: towerPrintInk.withValues(alpha: .85))),
                ]),
              ]),
        ),
      );
}

/// The sworn oath in the hero's panel (Stats tab), one strip: the clan, its
/// level, the gain and the cost on their own lines.
class P551OathStrip extends StatelessWidget {
  const P551OathStrip({super.key, required this.oath, required this.level});
  final P551Oath oath;
  final int level;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
        decoration: BoxDecoration(
            color: towerPrintPaper,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: inkGold, width: 2)),
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(children: [
                Container(
                    width: 30,
                    height: 30,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                        shape: BoxShape.circle, color: inkDark),
                    child: ClanFlag(factionId: oath.clan, height: 19)),
                const SizedBox(width: 8),
                Expanded(
                    child: Text('Sworn: ${oath.name}',
                        style: p551Type(16, weight: FontWeight.w700))),
                for (var i = 0; i < 3; i++)
                  Container(
                    width: 24,
                    margin: const EdgeInsets.only(left: 3),
                    padding: const EdgeInsets.symmetric(vertical: 1),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                        color: i < level ? towerPrintInk : Colors.transparent,
                        border: Border.all(color: towerPrintInk)),
                    child: Text(['I', 'II', 'III'][i],
                        style: p551Type(11,
                            weight: FontWeight.w700,
                            color: i < level
                                ? towerPrintPaper
                                : towerPrintInk)),
                  ),
              ]),
              const SizedBox(height: 6),
              P551OathLine(gain: true, text: oath.gains[level - 1], size: 13),
              const SizedBox(height: 4),
              P551OathLine(gain: false, text: oath.cost, size: 13),
              const SizedBox(height: 4),
              Text(level < 3
                  ? 'Grows at the guardian of floor ${level == 1 ? 15 : 25}.'
                  : 'Fully grown.',
                  style: p551Type(12,
                      color: towerPrintInk.withValues(alpha: .75))),
            ]),
      );
}
