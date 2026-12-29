// The block of a fighter on the fight board (UX, the user's pick "C,
// nameplate and gems"): a nameplate across the top (the side's or the group's
// colour, its emblem, the name, the rank), under it the head with the armour
// and the damage as two gems on its corner, the health bar beside it, the
// status chips and the intent under the bar. The numbers sit in the same place
// on every block; only the nameplate, the emblem and the corner ornament say
// whom the party fights (enemy_groups.dart).
//
// This widget only draws: what each part holds (the bar, the chips, the
// intent) and what a tap does stay with the fight (fight_board_view.dart).
import 'package:flutter/material.dart';

import 'fit_words_text.dart';

import '../screens/tower/ink/ink_palette.dart';
import '../screens/tower/tower_look.dart' show TowerPanelStyle;
import '../theme/icon_sizes.dart';
import '../theme/palette.dart';
import '../theme/pixel_chip.dart';
import '../theme/stitched_ink.dart';
import 'enemy_groups.dart';

/// A weakness (×3, red) or a resistance (×½, grey) on a foe's nameplate:
/// the element's icon and the factor. [lit] rings the weak mark while the
/// picked die is of that element (the hint under the dice says the same).
class FightMark {
  const FightMark({
    required this.icon,
    required this.text,
    required this.weak,
    this.lit = false,
    this.tip,
  });
  final IconData icon;
  final String text;
  final bool weak;
  final bool lit;
  final String? tip;
}

/// How a fighter ranks: an Elite's frame goes gold, a boss's too, with its mark.
enum FightRank { normal, elite, boss }

/// Lets the plates under it wrap a long name on two lines (a rival's half-width
/// panels) instead of shrinking it.
class FightNameWrap extends InheritedWidget {
  const FightNameWrap({super.key, required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<FightNameWrap>() != null;

  @override
  bool updateShouldNotify(FightNameWrap old) => false;
}

/// A plate narrower than this (three foes side by side) puts a foe's marks and
/// rank on a line under its name.
const double _narrowPlate = 135;

/// A plate narrower than this (two foes on a small phone, #1766) keeps its
/// name whole the same way: never broken inside a word, 9 px at the least, on
/// two lines, its marks under it. Wider plates keep the name on one line.
const double _tightPlate = 180;

class FightBlock extends StatelessWidget {
  const FightBlock({
    super.key,
    required this.name,
    this.plainName = '',
    required this.plateColor,
    required this.head,
    required this.bar,
    this.chips = const [],
    this.intent,
    this.order,
    this.rank = FightRank.normal,
    this.group,
    this.groupName,
    this.marks = const [],
    this.armor,
    this.damage,
    this.fill,
    this.borderColor,
    this.borderWidth,
    this.dieIcon,
  });

  /// The nameplate's text, its colour, and the turn number before the name.
  final String name;

  /// The foe's name without its affixes, for a plate too narrow for the
  /// title (two foes on a small phone, #1766); '' when unset.
  final String plainName;
  final Color plateColor;
  final int? order;
  final FightRank rank;

  /// The enemy's group: its emblem on the nameplate and its corner ornament.
  /// Null for the party.
  final EnemyGroup? group;

  /// The group's name in the player's language, said by the emblem's tooltip
  /// and its screen-reader label (v1.1003).
  final String? groupName;

  /// Weakness and resistance marks, on the nameplate after the name.
  final List<FightMark> marks;

  /// The head (about 32 dp), the health bar, the status chips and the intent.
  final Widget head;
  final Widget bar;
  final List<Widget> chips;

  /// A foe's die as a small icon under its bar on the Tower's plate: the
  /// round's move, as far as the party reads it (the card leaves it out).
  final Widget? dieIcon;
  final Widget? intent;

  /// The gems on the head's corner; null hides one (an enemy with no guard).
  final int? armor;
  final int? damage;

  /// The block's fill and frame; the frame defaults to the plate's colour (gold
  /// for a rank).
  final Color? fill;
  final Color? borderColor;
  final double? borderWidth;

  static const double plateHeight = 17;

  Widget _emblem(EnemyGroup g, Color ink) {
    final emblem = GroupEmblem(g, size: 13, color: ink);
    final label = groupName;
    if (label == null || label.isEmpty) return emblem;
    return Tooltip(
      message: label,
      child: Semantics(label: label, child: emblem),
    );
  }

  /// A plate whose name takes two lines (#1100).
  static const double plateHeightTwoLines = 26;

  Widget _markChip(BuildContext context, FightMark m, Color ink) {
    final inked = TowerPanelStyle.of(context);
    final colour = inked
        ? (m.weak ? inkRed : inkSlate)
        : (m.weak ? Palette.hot : Palette.slate);
    final chip = Container(
      key: Key(
        'fight_mark_${m.weak ? 'weak' : 'resist'}_${m.text}_${m.icon.codePoint}',
      ),
      margin: const EdgeInsets.only(left: 3),
      padding: const EdgeInsets.symmetric(horizontal: 3),
      decoration: BoxDecoration(
        color: Palette.apolloOutline,
        border: Border.all(color: colour, width: m.lit ? 2 : 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(m.icon, size: IconSize.inline, color: Palette.apolloCream),
          const SizedBox(width: 1),
          Text(
            m.text,
            style: TextStyle(
              fontSize: 9,
              height: 1,
              fontWeight: FontWeight.bold,
              color: m.weak ? Palette.apolloCream : Palette.slate,
            ),
          ),
        ],
      ),
    );
    final tip = m.tip;
    return tip == null ? chip : Tooltip(message: tip, child: chip);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final ranked = rank != FightRank.normal;
    // The Tower's fights are in ink (v1.1006): a black block, a paper bar on
    // its left (red for an Elite or a boss, or the fighter aimed at), a black
    // nameplate; no colour of the side, no ornament.
    final inked = TowerPanelStyle.of(context);
    final frame = inked
        ? (ranked || borderColor != null ? inkRed : inkPaper)
        : borderColor ?? (ranked ? Palette.goldDeep : plateColor);
    final plateInk = inked
        ? inkPaper
        : ThemeData.estimateBrightnessForColor(plateColor) == Brightness.light
            ? Palette.apolloOutline
            : Palette.apolloCream;
    final plate = inked ? inkBlack : plateColor;
    final g = group;
    if (inked) return _inkPlate(context, frame: frame);
    return DecoratedBox(
      key: Key('fight_block_${name}_${g?.id ?? 'ally'}'),
      decoration: inked
          ? BoxDecoration(
              color: inkBlack,
              border: Border(
                left: BorderSide(color: frame, width: 4),
                top: const BorderSide(color: inkSlate),
                right: const BorderSide(color: inkSlate),
                bottom: const BorderSide(color: inkSlate),
              ),
            )
          : ShapeDecoration(
              color: fill ?? scheme.surface,
              shape: PixelChipBorder(
                side: BorderSide(
                  color: frame,
                  width: borderWidth ?? (ranked ? 3 : 2),
                ),
                step: 3,
                steps: 3,
              ),
            ),
      child: CustomPaint(
        foregroundPainter: g == null || inked
            ? null
            : OrnamentPainter(
                g.ornament,
                Color.lerp(plateColor, Palette.apolloCream, 0.55)!,
                Palette.apolloOutline,
              ),
        child: LayoutBuilder(
          builder: (context, box) {
            // The marks sit on the plate while the name stays readable beside
            // them; otherwise they drop to the chip row under it.
            final ranked = rank != FightRank.normal;
            // A name that cannot stay readable on one line takes two, and its
            // marks go under the plate.
            final twoLines = !_nameFitsBeside(
              box.maxWidth,
              ranked: ranked,
              marks: 0,
            );
            // A name of three lines (a pack's "Armoured Frenzied Harbour Rat")
            // is set at 8 px to fit the plate, not squeezed down to about 6.
            final tall = twoLines && _linesOfName(box.maxWidth, ranked) > 2;
            final onPlate = !twoLines &&
                (marks.isEmpty ||
                    _nameFitsBeside(
                      box.maxWidth,
                      ranked: ranked,
                      marks: marks.length,
                    ));
            return Column(
              children: [
                Container(
                  height: twoLines ? plateHeightTwoLines : plateHeight,
                  margin: const EdgeInsets.fromLTRB(3, 3, 3, 0),
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  color: plate,
                  child: Row(
                    children: [
                      if (g != null) ...[
                        _emblem(g, plateInk),
                        const SizedBox(width: 3),
                      ] else if (order != null) ...[
                        Text(
                          '$order',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            color: plateInk,
                          ),
                        ),
                        const SizedBox(width: 3),
                      ],
                      Expanded(
                        child: twoLines
                            ? LayoutBuilder(
                                builder: (context, line) => FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: ConstrainedBox(
                                    constraints: BoxConstraints(
                                      maxWidth: line.maxWidth,
                                    ),
                                    child: Text(
                                      name,
                                      maxLines: 3,
                                      style: TextStyle(
                                        fontFamily: InkFonts.display,
                                        fontSize: tall ? 8 : 11,
                                        height: 1.02,
                                        color: plateInk,
                                      ),
                                    ),
                                  ),
                                ),
                              )
                            : FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  name,
                                  maxLines: 1,
                                  style: TextStyle(
                                    fontFamily: InkFonts.display,
                                    fontSize: 13,
                                    height: 1,
                                    color: plateInk,
                                  ),
                                ),
                              ),
                      ),
                      if (marks.isNotEmpty && onPlate)
                        for (final m in marks) _markChip(context, m, plateInk),
                      // A two-line plate keeps the badge's icon only: the frame says the rest.
                      if (ranked) _rankMark(plateInk, iconOnly: twoLines),
                    ],
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(5, 3, 5, 2),
                    child: Row(
                      children: [
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            SizedBox(
                              width: 32,
                              height: 32,
                              child: inked
                                  // The Tower's ink: the portrait in greys.
                                  ? ColorFiltered(
                                      colorFilter: _inkHead,
                                      child: head,
                                    )
                                  : head,
                            ),
                            if (armor != null)
                              Positioned(
                                left: -2,
                                bottom: -12,
                                child: _gem(
                                  context,
                                  Icons.shield_outlined,
                                  '$armor',
                                  Palette.slate,
                                ),
                              ),
                            if (damage != null)
                              Positioned(
                                right: -6,
                                bottom: -12,
                                child: _gem(
                                  context,
                                  Icons.bolt,
                                  '$damage',
                                  Palette.hot,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              bar,
                              const SizedBox(height: 3),
                              SizedBox(
                                height: 20,
                                child: Row(
                                  children: [
                                    if (!onPlate)
                                      Flexible(
                                        flex: 2,
                                        child: ConstrainedBox(
                                          constraints: const BoxConstraints(
                                            maxWidth: 104,
                                          ),
                                          child: FittedBox(
                                            fit: BoxFit.scaleDown,
                                            alignment: Alignment.centerLeft,
                                            child: Row(
                                              children: [
                                                if (!onPlate)
                                                  for (final m in marks)
                                                    _markChip(
                                                      context,
                                                      m,
                                                      plateInk,
                                                    ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    Expanded(
                                      child: SingleChildScrollView(
                                        scrollDirection: Axis.horizontal,
                                        child: Row(children: chips),
                                      ),
                                    ),
                                    if (intent != null)
                                      Flexible(
                                        flex: 0,
                                        child: ConstrainedBox(
                                          constraints: const BoxConstraints(
                                            maxWidth: 92,
                                          ),
                                          child: intent,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  /// The Tower's version (v1.1008): not a card but a skewed black nameplate
  /// laid over the figure's picture: the name (its weakness marks and rank
  /// beside it) and a thin health bar, as in the approved A. The numbers, the
  /// gems, the status chips and the intent are one tap away, in the fighter's
  /// sheet. The head is left out: the chibi stands in the panel behind it.
  Widget _inkPlate(BuildContext context, {required Color frame}) {
    final ranked = rank != FightRank.normal;
    final g = group;
    // Half-width panels: the name wraps and the marks go on a line of their
    // own, so the whole name reads.
    final halfWidth = FightNameWrap.of(context);
    // Three foes' plates are about as narrow: a foe with marks or a rank does
    // the same, so its name keeps a line of its own (#1727).
    return LayoutBuilder(
      builder: (context, room) {
        // Three foes side by side: every plate keeps room for three lines of
        // name and a line of marks, so the three bars sit level.
        final narrow = !halfWidth && room.maxWidth < _narrowPlate;
        // Two foes on a small phone: a long name with its marks beside it
        // shrank to a few pixels on one line (#1766).
        final tight = !halfWidth && !narrow && room.maxWidth < _tightPlate;
        // There the plate shows the plain name ("Inquisition Auxiliary"), as
        // three foes' plates do: the title with its affixes is in the sheet.
        final shown = tight && plainName.isNotEmpty ? plainName : name;
        final wrap = halfWidth || narrow || tight;
        final marksUnder = wrap;
        final nameSize = room.maxWidth < 120 ? 10.5 : 12.0;
        return Container(
          key: Key('fight_block_${name}_${g?.id ?? 'ally'}'),
          child: Transform(
            transform: Matrix4.skewX(-0.2),
            child: Container(
              padding: const EdgeInsets.fromLTRB(8, 3, 8, 4),
              decoration: BoxDecoration(
                color: inkBlack.withValues(alpha: 0.92),
                border: Border(
                  left: BorderSide(color: frame, width: 3),
                  bottom: BorderSide(
                    color: frame == inkPaper ? inkSlate : frame,
                  ),
                ),
              ),
              child: Transform(
                transform: Matrix4.skewX(0.2),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        if (g != null) ...[
                          _emblem(g, inkPaper),
                          const SizedBox(width: 3),
                        ] else if (order != null) ...[
                          Text(
                            '$order',
                            style: const TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              color: inkGrey,
                            ),
                          ),
                          const SizedBox(width: 3),
                        ],
                        Expanded(
                          child: wrap
                              ? ConstrainedBox(
                                  constraints: BoxConstraints(
                                    minHeight: narrow ? nameSize * 1.05 * 2 : 0,
                                  ),
                                  child: Align(
                                    alignment: Alignment.centerLeft,
                                    // Never a break inside a word: the size shrinks
                                    // to the longest word (about 9 px at the
                                    // least), then two lines.
                                    child: FitWordsText(
                                      shown,
                                      maxLines: tight ? 1 : (narrow ? 2 : 3),
                                      minScale: narrow
                                          ? 9 / nameSize
                                          : (tight ? 9 / nameSize : 0.62),
                                      textAlign: TextAlign.left,
                                      style: TextStyle(
                                        fontFamily: InkFonts.display,
                                        fontSize: nameSize,
                                        height: 1.05,
                                        color: inkPaper,
                                      ),
                                    ),
                                  ),
                                )
                              : FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    name,
                                    maxLines: 1,
                                    style: const TextStyle(
                                      fontFamily: InkFonts.display,
                                      fontSize: 13,
                                      height: 1,
                                      color: inkPaper,
                                    ),
                                  ),
                                ),
                        ),
                        if (!marksUnder) ...[
                          for (final m in marks)
                            _markChip(context, m, inkPaper),
                          if (ranked) _rankMark(inkPaper, iconOnly: true),
                        ],
                        // The numbers, the status marks and the intent are one tap
                        // away (the fighter's sheet): the plate says so.
                        // Three foes: no room for it; the plate itself opens the sheet.
                        if (!narrow &&
                            (armor != null ||
                                damage != null ||
                                chips.isNotEmpty ||
                                intent != null))
                          const Padding(
                            padding: EdgeInsets.only(left: 4),
                            child: Icon(
                              Icons.info_outline,
                              size: IconSize.inline,
                              color: inkGrey,
                            ),
                          ),
                      ],
                    ),
                    if (marksUnder &&
                        (narrow || tight || marks.isNotEmpty || ranked))
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: narrow || tight ? 20 : 0,
                          ),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Row(
                                children: [
                                  for (final m in marks)
                                    _markChip(context, m, inkPaper),
                                  if (ranked)
                                    _rankMark(inkPaper, iconOnly: true),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    const SizedBox(height: 4),
                    bar,
                    if (dieIcon != null || chips.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 3),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          // The die's tile, then the effects on this fighter as
                          // small icons with their count; a tap on one opens its
                          // pop-in (v2.10.312, the user's design).
                          child: narrow
                              // One row, scaled to the plate (three foes).
                              ? FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Row(
                                    key: const Key('fight_plate_effects'),
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      for (final c in [
                                        if (dieIcon != null) dieIcon!,
                                        ...chips,
                                      ]) ...[c, const SizedBox(width: 4)],
                                    ],
                                  ),
                                )
                              : Wrap(
                                  key: const Key('fight_plate_effects'),
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  spacing: 4,
                                  children: [
                                    if (dieIcon != null) dieIcon!,
                                    ...chips,
                                  ],
                                ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  /// Whether the name stays at a readable size (at least 85 % of its 13 sp,
  /// on one line) on a plate [width] wide with its emblem or number, [marks]
  /// marks and its rank beside it.
  /// How many lines the name takes at the two-line plate's size (11 px).
  int _linesOfName(double width, bool ranked) {
    final painter = TextPainter(
      text: TextSpan(
        text: name,
        style: const TextStyle(
          fontFamily: InkFonts.display,
          fontSize: 11,
          height: 1.02,
        ),
      ),
      maxLines: 3,
      textDirection: TextDirection.ltr,
    )..layout(
        maxWidth: (width - 6 - 8 - 16 - (ranked ? 16 : 0)).clamp(20, 1000),
      );
    return painter.computeLineMetrics().length;
  }

  bool _nameFitsBeside(
    double width, {
    required bool ranked,
    required int marks,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: name,
        style: const TextStyle(
          fontFamily: InkFonts.display,
          fontSize: 13,
          height: 1,
        ),
      ),
      maxLines: 1,
      textDirection: TextDirection.ltr,
    )..layout();
    // Margins 6, padding 8, emblem or number 16, a mark about 33, the rank 48.
    final room = width - 6 - 8 - 16 - marks * 33 - (ranked ? 48 : 0);
    return room >= painter.width * 0.85;
  }

  Widget _rankMark(Color ink, {bool iconOnly = false}) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            rank == FightRank.boss ? Icons.workspace_premium : Icons.star,
            size: IconSize.inline,
            color: ink,
          ),
          if (!iconOnly) ...[
            const SizedBox(width: 1),
            Text(
              rank == FightRank.boss ? 'BOSS' : 'ELITE',
              style: TextStyle(
                fontFamily: InkFonts.system,
                fontSize: 8,
                height: 1,
                color: ink,
              ),
            ),
          ],
        ],
      );

  /// A gem on the head's corner: the number in the readable face, a small mark
  /// over it.
  Widget _gem(BuildContext context, IconData icon, String value, Color color) {
    final scheme = Theme.of(context).colorScheme;
    // Ink: a square gem, paper (red for the damage).
    final inked = TowerPanelStyle.of(context);
    if (inked) color = icon == Icons.bolt ? inkRed : inkPaper;
    return Container(
      width: 19,
      height: 19,
      decoration: inked
          ? BoxDecoration(
              color: inkBlack,
              border: Border.all(color: color, width: 1.5),
            )
          : ShapeDecoration(
              color: scheme.surface,
              shape: PixelChipBorder(
                side: BorderSide(color: color, width: 1.5),
                step: 2,
                steps: 2,
              ),
            ),
      alignment: Alignment.center,
      // A long number (a boss's armour, a big blow) shrinks to the gem.
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 1),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: IconSize.inline, color: color),
              Text(
                value,
                maxLines: 1,
                softWrap: false,
                style: TextStyle(
                  fontFamily: InkFonts.prose,
                  fontWeight: FontWeight.w700,
                  fontSize: 8,
                  height: 1,
                  color: scheme.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A portrait in the ink greys.
const ColorFilter _inkHead = ColorFilter.matrix(<double>[
  0.40, 0.40, 0.40, 0, 0, //
  0.40, 0.40, 0.40, 0, 4,
  0.42, 0.42, 0.42, 0, 8,
  0, 0, 0, 1, 0,
]);
