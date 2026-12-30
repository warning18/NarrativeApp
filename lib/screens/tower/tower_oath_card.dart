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
import '../../l10n/app_strings.dart';
import '../../providers/clans_provider.dart';
import '../../theme/stitched_ink.dart';
import '../../theme/icon_sizes.dart';
import '../../theme/palette.dart' show Palette;
import '../../utils/face_style.dart';
import 'ink/ink_palette.dart';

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

/// Gain, cost, the three steps and when it grows: the body of every oath
/// card (the art review of 30 December 2026). GAIN and COST share one column
/// so both sentences start at the same x; the steps are one track, I II III
/// joined by a line, the floors that raise it by II and III, each step's
/// figure under its box with the fight's own sign before the row. [dark]:
/// on the oath's own moment, the sheet, the notice (paper ink otherwise).
/// [tall]: a tall phone's larger words; [short]: a short phone's smaller
/// track.
class TowerOathTermsView extends ConsumerWidget {
  const TowerOathTermsView({
    super.key,
    required this.oath,
    this.step = 1,
    this.descent = false,
    this.dark = false,
    this.size = 13,
    this.tall = false,
    this.short = false,
  });

  final TowerOath oath;
  final int step;
  final bool descent, dark, tall, short;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ink = dark ? inkPaper : inkOnPaper;
    final gainInk = dark ? inkGold : inkVerdigris;
    final costInk = dark ? Palette.warnRed : inkRedDeep;
    final gainSize = tall ? 18.0 : size;
    final costSize = tall ? 17.0 : size;
    Widget label(String t, Color tone, double at) => Padding(
          padding: const EdgeInsets.only(right: 8),
          child: Text(t.toUpperCase(),
              style: inkDisplay(at - 1, tone, height: 1.45)),
        );
    final gain = towerOathGainText(ref, oath, step);
    return Column(
      key: Key('tower_oath_terms_${oath.name}'),
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Table(
          columnWidths: const {
            0: IntrinsicColumnWidth(),
            1: FlexColumnWidth(),
          },
          defaultVerticalAlignment: TableCellVerticalAlignment.top,
          children: [
            TableRow(children: [
              label(tr(ref, 'tower_bargain_gain'), gainInk, gainSize),
              Text.rich(
                TextSpan(children: [
                  TextSpan(text: gain),
                  // The Crows' gain is the fight's Momentum: its own mark.
                  if (oath == TowerOath.crows)
                    WidgetSpan(
                        alignment: PlaceholderAlignment.middle,
                        child: Padding(
                          padding: const EdgeInsets.only(left: 6),
                          child: TowerOathMomentumMark(
                              colour: towerOathColour(ref, oath.name)),
                        )),
                ]),
                key: const Key('tower_oath_gain'),
                style: inkProse(gainSize, ink, height: 1.3)
                    .copyWith(fontWeight: FontWeight.w700),
              ),
            ]),
            const TableRow(
                children: [SizedBox(height: 6), SizedBox(height: 6)]),
            TableRow(children: [
              label(tr(ref, 'tower_bargain_cost'), costInk, costSize),
              Text(towerOathCostText(ref, oath, step),
                  key: const Key('tower_oath_cost'),
                  style: inkProse(costSize, ink, height: 1.3)),
            ]),
          ],
        ),
        const SizedBox(height: 8),
        TowerOathTrack(
            oath: oath, step: step, descent: descent, dark: dark, short: short),
      ],
    );
  }
}

/// The Crows' Momentum as the fight shows it: chevrons, then three diamonds.
class TowerOathMomentumMark extends StatelessWidget {
  const TowerOathMomentumMark({super.key, required this.colour});
  final Color colour;

  @override
  Widget build(BuildContext context) => Row(
        key: const Key('tower_oath_momentum_mark'),
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.keyboard_double_arrow_right,
              size: IconSize.inline, color: colour),
          for (var i = 0; i < 3; i++)
            Padding(
              padding: const EdgeInsets.only(right: 1),
              child: Transform.rotate(
                angle: 0.785,
                child: Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                        color: i == 0 ? colour : Colors.transparent,
                        border: Border.all(color: colour, width: 1))),
              ),
            ),
        ],
      );
}

/// The oath's three steps as one track: I, II, III joined by a line, the
/// current one filled in the clan's colour, "15" and "25" (depths 12 and 18)
/// by the steps they open, and under each box its figure(s), the fight's own
/// sign before each row (the Vigil's heart, the Crows' shield, the
/// Dominion's blow and skill; a cost that grows in soft red).
class TowerOathTrack extends ConsumerWidget {
  const TowerOathTrack({
    super.key,
    required this.oath,
    required this.step,
    this.descent = false,
    this.dark = true,
    this.short = false,
  });

  final TowerOath oath;
  final int step;
  final bool descent, dark, short;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ink = dark ? inkPaper : inkOnPaper;
    final soft = dark ? Palette.seamLight : inkSlate;
    final costInk = dark ? Palette.warnRed : inkRedDeep;
    final colour = towerOathColour(ref, oath.name);
    final views = [
      for (var s = 1; s <= 3; s++) towerOathTermsAt(oath, s).view()
    ];
    final grows = descent ? descentOathGrowDepths : towerOathGrowFloors;
    final boxW = short ? 32.0 : 40.0, boxH = short ? 22.0 : 26.0;
    final valueSize = short ? 14.0 : 16.0;
    // The rows of figures, each with its sign.
    final rows = <(IconData?, Color, List<String>)>[
      (
        switch (oath) {
          TowerOath.vigil => FaceKind.heal.icon,
          TowerOath.crows => Icons.shield_outlined,
          TowerOath.dominion => FaceKind.attack.icon,
          _ => null,
        },
        ink,
        [for (var s = 1; s <= 3; s++) _short(oath, s)],
      ),
      if (oath == TowerOath.dominion)
        (
          Icons.auto_awesome,
          ink,
          [for (final v in views) '+${v.skillGainFigure ?? 0}'],
        ),
      if (views.map((v) => v.costFigure).toSet().length > 1)
        (
          FaceKind.attack.icon,
          costInk,
          [for (final v in views) '\u2212${v.costFigure}'],
        ),
    ];
    final hasSigns = rows.any((r) => r.$1 != null);
    // A figure may be wider than its box ("25 %"): the column grows, never
    // the line count.
    Widget cell(Widget child) => ConstrainedBox(
        constraints: BoxConstraints(minWidth: boxW),
        child: Center(child: child));
    Color joinTone(bool lit) => lit ? colour : soft.withValues(alpha: .6);
    Widget join(bool lit) =>
        Container(width: 14, height: 2, color: joinTone(lit));
    TableRow line(List<Widget> boxes, {Widget? lead, bool joins = false}) =>
        TableRow(children: [
          if (hasSigns) lead ?? const SizedBox.shrink(),
          boxes[0],
          joins ? Center(child: join(step >= 2)) : const SizedBox.shrink(),
          boxes[1],
          joins ? Center(child: join(step >= 3)) : const SizedBox.shrink(),
          boxes[2],
        ]);
    return Table(
      key: oath == TowerOath.dominion ? const Key('tower_oath_rows') : null,
      defaultColumnWidth: const IntrinsicColumnWidth(),
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      children: [
        // "15" and "25" by the steps they open.
        line([
          cell(const SizedBox.shrink()),
          cell(Text('${grows[0]}',
              key: const Key('tower_oath_grows_note'),
              style: inkProse(13, soft, height: 1.2))),
          cell(Text('${grows[1]}', style: inkProse(13, soft, height: 1.2))),
        ]),
        line([
          for (var s = 1; s <= 3; s++)
            // The joining line runs to the box's edge, however wide the
            // column under it.
            Stack(alignment: Alignment.center, children: [
              Positioned.fill(
                child: Row(children: [
                  Expanded(
                      child: s > 1
                          ? Container(height: 2, color: joinTone(step >= s))
                          : const SizedBox.shrink()),
                  SizedBox(width: boxW),
                  Expanded(
                      child: s < 3
                          ? Container(height: 2, color: joinTone(step > s))
                          : const SizedBox.shrink()),
                ]),
              ),
              Container(
                key: Key('tower_oath_step_$s'),
                width: boxW,
                height: boxH,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: s <= step ? colour : Colors.transparent,
                  border: Border.all(color: s <= step ? ink : soft, width: 2),
                ),
                child: Text(towerOathRoman(s),
                    style: inkDisplay(
                        short ? 11 : 13, s <= step ? inkOnPaper : soft)),
              ),
            ]),
        ], joins: true),
        for (final (icon, tone, figures) in rows)
          line(
            [
              for (var s = 1; s <= 3; s++)
                cell(Text(figures[s - 1],
                    softWrap: false,
                    style: inkProse(valueSize, s <= step ? tone : soft,
                            height: 1.25)
                        .copyWith(
                            fontWeight: s == step
                                ? FontWeight.w700
                                : FontWeight.w400))),
            ],
            lead: icon == null
                ? null
                : Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: Icon(icon, size: IconSize.inline, color: tone)),
          ),
      ],
    );
  }
}
