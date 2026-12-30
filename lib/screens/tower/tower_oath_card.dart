// The oath's terms on screen (oaths v2, the user's yes of 29 December 2026,
// docs/ux-shots/oaths-v2/): its gain first, its cost second, then three step
// boxes, each with that step's figure under it, filled to the step reached,
// and when it grows. One block for every place an oath is offered or shown:
// on paper (the loot page's oath row, the sworn-start sheet) and on the dark
// of the oath's own moment (TowerOathMoment). Narrative's words
// (docs/proposals/oaths-v2-words.md); Core's figures (TowerOathTerms).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/tower/tower_oath_terms.dart';
import '../../l10n/app_locale.dart';
import '../../l10n/app_strings.dart';
import '../../providers/clans_provider.dart';
import '../../theme/stitched_ink.dart';
import 'ink/ink_palette.dart';
import 'tower_ink_tabs.dart' show towerFaceKindAbbr;

/// The oath's terms at [step] (1 to 3), as a screen reads them: the parts
/// both on, whatever the debug switch (the card says what the oath is).
TowerOathTerms towerOathTermsAt(TowerOath oath, int step) =>
    TowerOathTerms.of(oath, step.clamp(1, 3), parts: TowerOathParts.both);

/// The gain's sentence of [oath] at [step] (Narrative's words, Core's
/// figures).
String towerOathGainText(WidgetRef ref, TowerOath oath, int step) {
  final t = towerOathTermsAt(oath, step);
  final v = t.view();
  final key = oath == TowerOath.crows
      ? 'tower_oath_crows_gain_${v.step}'
      : 'tower_oath_${oath.name}_gain';
  return tr(ref, key)
      .replaceAll('{n}', '${v.gainFigure}')
      .replaceAll('{m}', '${v.skillGainFigure ?? ''}')
      .replaceAll('{max}', '${v.mireCap ?? ''}');
}

/// The cost's sentence of [oath] at [step].
String towerOathCostText(WidgetRef ref, TowerOath oath, int step) =>
    tr(ref, 'tower_oath_${oath.name}_cost')
        .replaceAll('{n}', '${towerOathTermsAt(oath, step).view().costFigure}');

/// "Grows after floors 15 and 25." (depths 12 and 18 in the Descent).
String towerOathGrowsNote(WidgetRef ref, {bool descent = false}) {
  final at = descent ? descentOathGrowDepths : towerOathGrowFloors;
  return tr(ref, descent ? 'descent_oath_grows_note' : 'tower_oath_grows_note')
      .replaceAll('{a}', '${at[0]}')
      .replaceAll('{b}', '${at[1]}');
}

/// Where the clan's die comes with an oath of the second version: after the
/// first growth ("Their die, after floor 15").
String towerOathDieLabel(WidgetRef ref, {bool descent = false}) => tr(ref,
        descent ? 'descent_oath_their_die_after' : 'tower_oath_their_die_after')
    .replaceAll('{n}',
        '${(descent ? descentOathGrowDepths : towerOathGrowFloors).first}');

/// "Their die after floor 15: Lantern Die".
String towerOathDieLine(WidgetRef ref, String dieName,
        {bool descent = false}) =>
    tr(ref, descent ? 'descent_oath_die_after' : 'tower_oath_die_after')
        .replaceAll('{n}',
            '${(descent ? descentOathGrowDepths : towerOathGrowFloors).first}')
        .replaceAll('{die}', dieName);

/// "I", "II", "III".
String towerOathRoman(int step) =>
    const ['I', 'II', 'III'][(step - 1).clamp(0, 2)];

/// One step's figure, short, under its box: "+1", "25%", "2", or for the
/// Dominion its attack bonus (the skills' is in the sentence).
String _short(TowerOath oath, int step) {
  final n = towerOathTermsAt(oath, step).view().gainFigure;
  return switch (oath) {
    TowerOath.dominion || TowerOath.vigil => '+$n',
    TowerOath.compact => '$n%',
    _ => '$n',
  };
}

/// The clan's own colour (its banner's), for the step boxes and its sign.
Color towerOathColour(WidgetRef ref, String clanId) {
  final f = ref.watch(factionsProvider)[clanId];
  return f == null ? inkGold : Color(f.color | 0xFF000000);
}

/// Gain, cost, the three steps and when it grows: the body of every oath card.
/// [dark]: on the oath's own moment (paper ink otherwise).
class TowerOathTermsView extends ConsumerWidget {
  const TowerOathTermsView({
    super.key,
    required this.oath,
    this.step = 1,
    this.descent = false,
    this.dark = false,
    this.size = 13,
  });

  final TowerOath oath;
  final int step;
  final bool descent, dark;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ink = dark ? inkPaper : inkOnPaper;
    final soft = dark ? inkGrey : inkSlate;
    final gainInk = dark ? inkGold : inkVerdigris;
    final costInk = dark ? inkSand : inkRedDeep;
    final colour = towerOathColour(ref, oath.name);
    final costs = [
      for (var s = 1; s <= 3; s++) towerOathTermsAt(oath, s).view().costFigure,
    ];
    final costGrows = costs.toSet().length > 1;
    // The Dominion's skills grow on their own row (+1 / +1 / +2).
    final skills = oath == TowerOath.dominion
        ? [
            for (var s = 1; s <= 3; s++)
              towerOathTermsAt(oath, s).view().skillGainFigure ?? 0,
          ]
        : null;
    final lang = ref.watch(appLanguageProvider);
    final prose = inkProse(size, ink, height: 1.25);
    Widget line(String label, Color tone, String text, bool bold, Key key) =>
        Text.rich(
          TextSpan(children: [
            TextSpan(
                text: '${label.toUpperCase()}\u2002',
                style: inkDisplay(size - 2, tone, height: 1.25)),
            TextSpan(
                text: text,
                style: prose.copyWith(
                    fontWeight: bold ? FontWeight.w700 : FontWeight.w400)),
          ]),
          key: key,
        );
    Widget box(int s) {
      final on = s <= step;
      final figure = inkProse(size - 2, on ? ink : soft, height: 1.2)
          .copyWith(fontWeight: s == step ? FontWeight.w700 : FontWeight.w400);
      return Padding(
        padding: const EdgeInsets.only(right: 10),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            key: Key('tower_oath_step_$s'),
            width: 26,
            height: 18,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: on ? colour : Colors.transparent,
              border: Border.all(color: on ? ink : soft, width: 2),
            ),
            child: Text(towerOathRoman(s),
                style: inkDisplay(size - 3, on ? inkOnPaper : soft)),
          ),
          const SizedBox(height: 2),
          Text(_short(oath, s), style: figure),
          if (skills != null) Text('+${skills[s - 1]}', style: figure),
          if (costGrows)
            Text('\u2212${costs[s - 1]}',
                style: figure.copyWith(color: on ? costInk : soft)),
        ]),
      );
    }

    return Column(
      key: Key('tower_oath_terms_${oath.name}'),
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        line(
            tr(ref, 'tower_bargain_gain'),
            gainInk,
            towerOathGainText(ref, oath, step),
            true,
            const Key('tower_oath_gain')),
        const SizedBox(height: 4),
        line(
            tr(ref, 'tower_bargain_cost'),
            costInk,
            towerOathCostText(ref, oath, step),
            false,
            const Key('tower_oath_cost')),
        const SizedBox(height: 6),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Two rows of figures: each says what it counts (ATK, SKL).
          if (skills != null)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: Column(
                  key: const Key('tower_oath_rows'),
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const SizedBox(height: 20),
                    for (final kind in const ['Attack', 'Skill'])
                      Text(towerFaceKindAbbr(kind, lang),
                          style: inkDisplay(size - 4, soft, height: 1.5)),
                  ]),
            ),
          for (var s = 1; s <= 3; s++) box(s),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 1),
              child: Text(towerOathGrowsNote(ref, descent: descent),
                  key: const Key('tower_oath_grows_note'),
                  style: inkProse(size - 2, soft, height: 1.25)
                      .copyWith(fontStyle: FontStyle.italic)),
            ),
          ),
        ]),
      ],
    );
  }
}
