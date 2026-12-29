// The card of a Tower table in its type's style (v2.10.26, the user's pick):
// one rounded card for every type, told apart by its stock, name band, edge,
// picture and label, so a type reads at a glance and never by colour alone
// (its label stays; the corner badge went in 2.10.520). Skill: cream with a black band. Rank-up: the
// skill's card with a gold edge, a gold band and a "+1" stamp. Die: black.
// Spell: violet with a double line. A clan's gift: slate with the clan's hue
// across the top. Gear: iron with rivets. Supplies: tan with a stitched edge.
// Purse: black with a gold stitched edge and a coin.
//
// Drawn at 122 x 201 and scaled by the fan (ClanHandFan fits any card to its
// own size), so its text keeps the same shape at every width.
import '../../widgets/weather_holes.dart' show NoWeather;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../widgets/clan_offer_gifts.dart' show HandCardCover;

import '../../widgets/fit_words_text.dart';

import '../../theme/stitched_ink.dart' show inkDisplay, inkProse;
import 'tower_card_art.dart' show towerCardSealBlank;
import 'tower_halo.dart';
import 'tower_tattoo_back.dart';
import '../../theme/palette.dart' show Palette;
import 'ink/ink_palette.dart';
import 'tower_oath_line.dart';
import 'tower_print_card.dart';

/// The styles, one per kind of card on a table.
enum TowerCardStyle {
  skill,
  rankUp,
  die,
  spell,
  gift,
  gear,
  bundle,
  purse,
  statPick,

  /// Rules 10's cards: a rare rule card (gold-edged black) and the fuse card
  /// (deep red).
  rare,
  fuse,
}

/// Art's ink grounds behind the picture, by kind of card (v2.10.409, the
/// user's pick of 21 December): the skill's also the rank-up's. A rare, fuse,
/// gamble, stat point, clan or oath card has none.
const Map<TowerCardStyle, String> towerCardGrounds = {
  TowerCardStyle.skill: 'assets/visuals/tower_cards/card_bg_skill.png',
  TowerCardStyle.rankUp: 'assets/visuals/tower_cards/card_bg_skill.png',
  TowerCardStyle.gear: 'assets/visuals/tower_cards/card_bg_gear.png',
  TowerCardStyle.bundle: 'assets/visuals/tower_cards/card_bg_potion.png',
  TowerCardStyle.die: 'assets/visuals/tower_cards/card_bg_die.png',
  TowerCardStyle.spell: 'assets/visuals/tower_cards/card_bg_spell.png',
  TowerCardStyle.purse: 'assets/visuals/tower_cards/card_bg_purse.png',
};

/// The type size and lines of [power], a card's effect, in a box [width] by
/// [height]: its own size, else the largest down to [towerPowerMin] that shows
/// every word (a held card read "Stun for 1 t…", 2.10.524), and the height it
/// takes; lines 0 when not one fits. [page]: the text style the card is drawn
/// under, whose letter spacing counts.
({double size, int lines, double height}) towerPowerFit(
  String power,
  double width,
  double height,
  TextScaler scaler, {
  bool small = false,
  TextStyle page = const TextStyle(),
}) {
  TextStyle styleAt(double size) => page.merge(_powerStyle(size, inkBlack));
  final base = small
      ? 8.5
      : power.length > 26
          ? 9.0
          : 11.0;
  final want = small || power.length > 26 ? 3 : 2;
  for (var size = base; size >= towerPowerMin; size -= 0.5) {
    // Under its own size, or for a long effect, a third line when it fits.
    final line = _lineHeight(styleAt(size), scaler);
    final lines = math.min(size < base ? 3 : want, (height / line).floor());
    if (lines < 1) continue;
    final tp = TextPainter(
      text: TextSpan(text: power, style: styleAt(size)),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
      textScaler: scaler,
      maxLines: lines,
    )..layout(maxWidth: width);
    final cut = tp.didExceedMaxLines || tp.height > height;
    final taken = tp.height;
    tp.dispose();
    if (!cut) return (size: size, lines: lines, height: taken);
  }
  // Too long at any size: the words under the hand say the rest.
  final line = _lineHeight(styleAt(towerPowerMin), scaler);
  final lines = math.min(3, (height / line).floor());
  return (size: towerPowerMin, lines: lines, height: lines * line);
}

/// A line's real height in [style]: the font's rounds up, a hair over its size.
double _lineHeight(TextStyle style, TextScaler scaler) {
  final tp = TextPainter(
    text: TextSpan(text: 'Ag', style: style),
    textDirection: TextDirection.ltr,
    textScaler: scaler,
  )..layout();
  final h = tp.height;
  tp.dispose();
  return h;
}

/// The smallest type of a card's effect ([towerPowerFit]).
const double towerPowerMin = 7.5;

TextStyle _powerStyle(double size, Color ink) =>
    inkProse(size, ink).copyWith(fontWeight: FontWeight.w800, height: 1.15);

/// Whether [power], a card's effect line, is cut on the card's face (its
/// lines at the card's own size and width, as the card draws them): the
/// words under the hand say it again only then (2.10.520). [paneled]: the
/// card's details lie on one of Art's panels (a wider margin); [small]: a
/// longer card's smaller type (a spell, a fusion).
bool towerPowerCutOnFace(
  BuildContext context,
  String power, {
  bool paneled = true,
  bool small = false,
}) {
  final size = small
      ? 8.5
      : power.length > 26
          ? 9.0
          : 11.0;
  final want = small || power.length > 26 ? 3 : 2;
  final tp = TextPainter(
    text: TextSpan(
      text: power,
      style:
          DefaultTextStyle.of(context).style.merge(_powerStyle(size, inkBlack)),
    ),
    textAlign: TextAlign.center,
    textDirection: TextDirection.ltr,
    textScaler: MediaQuery.textScalerOf(context),
    maxLines: want,
  )..layout(maxWidth: towerStyledCardWidth - (paneled ? 20 : 12));
  final cut = tp.didExceedMaxLines;
  tp.dispose();
  return cut;
}

/// A material behind a card's details part, and the ink its text takes to
/// read on it (Art's notes, art/handoff/card-panels).
class TowerCardPanel {
  const TowerCardPanel(
    this.asset,
    this.ink, {
    this.padding = const EdgeInsets.fromLTRB(10, 11, 10, 8),
  });
  final String asset;
  final Color ink;

  /// The text's margin inside the panel (Art's safe area; the slate page's
  /// frame is thicker, so its words keep further in).
  final EdgeInsets padding;
}

/// The panels by kind of card (v2.10.412): parchment for a skill and a
/// rank-up, leather for gear, linen for supplies, a slate page for a spell,
/// felt for a die, burlap for a purse. A stat point, rare, fuse, gamble, clan
/// gift or oath card keeps its own body.
const Map<TowerCardStyle, TowerCardPanel> towerCardPanels = {
  TowerCardStyle.skill: TowerCardPanel(
    'assets/visuals/tower_cards/card_panel_skill.png',
    Palette.apolloNavy,
  ),
  TowerCardStyle.rankUp: TowerCardPanel(
    'assets/visuals/tower_cards/card_panel_skill.png',
    Palette.apolloNavy,
  ),
  TowerCardStyle.gear: TowerCardPanel(
    'assets/visuals/tower_cards/card_panel_gear.png',
    Palette.apolloOutline,
  ),
  TowerCardStyle.bundle: TowerCardPanel(
    'assets/visuals/tower_cards/card_panel_potion.png',
    Palette.apolloNavy,
  ),
  TowerCardStyle.spell: TowerCardPanel(
    'assets/visuals/tower_cards/card_panel_spell.png',
    Palette.apolloCream,
    padding: EdgeInsets.fromLTRB(10, 7, 10, 6),
  ),
  TowerCardStyle.die: TowerCardPanel(
    'assets/visuals/tower_cards/card_panel_die.png',
    Palette.apolloNavy,
  ),
  TowerCardStyle.purse: TowerCardPanel(
    'assets/visuals/tower_cards/card_panel_purse.png',
    Palette.apolloNavy,
  ),
};

/// Whether the loot, skill, spell and die cards are drawn as abstract prints
/// (tower_print_card.dart). Off: pictures for the user only, nothing shown.
bool towerPrintCardsOn = true;

/// The drawn size of a card (width x height); a fan scales it.
const double towerStyledCardWidth = 112;
const double towerStyledCardHeight = 207;

class _Look {
  const _Look({
    required this.stock,
    required this.ink,
    required this.edge,
    required this.band,
    required this.bandInk,
    this.edgeWidth = 1.5,
    this.dashed = false,
    this.twin = false,
    this.rivets = false,
  });
  final Color stock, ink, edge, band, bandInk;
  final double edgeWidth;
  final bool dashed, twin, rivets;
}

_Look _lookOf(TowerCardStyle s) => switch (s) {
      TowerCardStyle.skill => const _Look(
          stock: inkPaper,
          ink: inkOnPaper,
          edge: inkBlack,
          band: inkBlack,
          bandInk: inkPaper,
        ),
      TowerCardStyle.rankUp => const _Look(
          stock: inkPaper,
          ink: inkOnPaper,
          edge: inkGold,
          edgeWidth: 4,
          band: inkGold,
          bandInk: inkBlack,
        ),
      TowerCardStyle.die => const _Look(
          stock: inkBlack,
          ink: inkPaper,
          edge: inkPaper,
          band: inkPaper,
          bandInk: inkOnPaper,
        ),
      TowerCardStyle.spell => const _Look(
          stock: inkViolet,
          ink: inkPaper,
          edge: inkPaper,
          twin: true,
          band: inkPaper,
          bandInk: inkOnPaper,
        ),
      TowerCardStyle.gift => const _Look(
          stock: inkDark,
          ink: inkPaper,
          edge: inkPaper,
          band: inkDark,
          bandInk: inkPaper,
        ),
      TowerCardStyle.gear => const _Look(
          stock: inkIron,
          ink: inkPaper,
          edge: inkBlack,
          edgeWidth: 4,
          rivets: true,
          band: inkBlack,
          bandInk: inkPaper,
        ),
      TowerCardStyle.bundle => const _Look(
          stock: inkSand,
          ink: inkOnPaper,
          edge: inkOnPaper,
          dashed: true,
          band: inkOnPaper,
          bandInk: inkPaper,
        ),
      TowerCardStyle.statPick => const _Look(
          stock: inkVerdigris,
          ink: inkPaper,
          edge: inkPaper,
          band: inkBlack,
          bandInk: inkPaper,
        ),
      TowerCardStyle.rare => const _Look(
          stock: inkBlack,
          ink: inkPaper,
          edge: inkGold,
          edgeWidth: 4,
          twin: true,
          band: inkGold,
          bandInk: inkBlack,
        ),
      TowerCardStyle.fuse => const _Look(
          stock: inkRedDeep,
          ink: inkPaper,
          edge: inkGold,
          edgeWidth: 3,
          band: inkBlack,
          bandInk: inkPaper,
        ),
      TowerCardStyle.purse => const _Look(
          stock: inkBlack,
          ink: inkPaper,
          edge: inkGold,
          edgeWidth: 3,
          dashed: true,
          band: inkGold,
          bandInk: inkBlack,
        ),
    };

class TowerStyledCard extends StatelessWidget {
  const TowerStyledCard({
    super.key,
    required this.style,
    required this.kind,
    required this.name,
    required this.text,
    required this.vignette,
    required this.badge,
    this.nudge,
    this.power,
    this.note,
    this.noteColor,
    this.cost,
    this.notePips,
    this.stamp,
    this.hue,
    this.round = false,
    this.darkBadge = false,
    this.flag,
    this.small = false,
    this.contents,
    this.stats = const [],
    this.statsMore = 0,
    this.kindIcon,
    this.noteIcon,
    this.faces,
    this.art,
    this.ground,
    this.panel,
    this.rarity = 0,
    this.printType = '',
    this.printOk = false,
    this.printLine,
    this.clanChip,
    this.clanBannerId,
    this.bigArt = false,
  });

  /// The rarity, 0 common to 4 legendary (its dots on the print card).
  final int rarity;

  /// This card may be drawn as a print card (the caller says so for loot,
  /// skills, spells and dice; a clan's gift or oath, a stat point, a rare
  /// rule card and a fusion keep their own look).
  final bool printOk;

  /// A clan's gift on a print card: the pill's words ("Corneilles +2") and
  /// the banner that stands before them.
  /// A skill's frame picture (192 art px, its symbol in the middle).
  final bool bigArt;

  final String? clanChip;
  final String? clanBannerId;

  /// The one short line of a skill with no number (a print card).
  final String? printLine;

  /// The print card's type (towerPrintShapes): weapon, armour, shield, charm
  /// for gear; the others by their style.
  final String printType;

  /// The painted ground behind the picture (Art's ink set, v2.10.409): an
  /// asset path; the picture over it is then a keyed emblem, or an item's
  /// icon. Null: the picture's own paper ([towerCardGrounds]).
  final String? ground;

  /// Art's material under the name band (v2.10.412, the user's pick B: a
  /// material per kind), behind the details part; its text takes the panel's
  /// own ink ([TowerCardPanel.ink]). Null: the card's own stock.
  final TowerCardPanel? panel;

  final TowerCardStyle style;

  /// A piece of gear's numbers (v2.10.144): one row each, "ATK 2 +1", in
  /// place of the words. Empty for every other card.
  final List<TowerCardStat> stats;

  /// Stats beyond the rows the card can hold ("+2 more").
  final int statsMore;

  /// The piece's own icon, beside the kind line.
  final Widget? kindIcon;

  /// A die's faces as a row of discs, under its size (the die card).
  final Widget? faces;

  /// The worn piece's small icon, beside the note ("vs your Oakwood Staff").
  final Widget? noteIcon;

  /// The type's label ("Skill", "Gift · Crows", "Supplies").
  final String kind;
  final String name, text;

  /// Art's vignette (96 x 64) across the top.
  final String vignette;

  /// Instead of the vignette: the thing the card gives (a gear card's item).
  final Widget? art;

  /// The glyph of the card's kind. Not drawn any more (the user, 2.10.520:
  /// the corner badge said nothing the card does not); kept for callers.
  final Widget badge;

  /// "+1 INT": the stat a skill raises, as a small outlined chip.
  final String? nudge;

  /// What the card does in this hero's hands, in one bold line over its
  /// words ("Damage 9", a rank-up's "Damage 14 → 18"); null, none.
  final String? power;

  /// A small line under the words (a gift's standing).
  final String? note;

  /// The note as a warning (a caster's die with no Mana face, #1861): its
  /// own colour at full strength, a gap from the dice above; null, the card's
  /// soft ink.
  final Color? noteColor;

  /// What taking the card costs, in red under its words (the large purse's
  /// "\u22128 health"); null, nothing.
  final String? cost;

  /// Pips for the note's first line (a gift's way to its oath): they take the
  /// place of that line's numbers.
  final ({String word, int now, int gain, int max})? notePips;

  /// The gold stamp of a rank-up ("+1").
  final String? stamp;

  /// A clan's hue, drawn across the top of its gift.
  final Color? hue;

  /// A round badge (a purse's coin).
  final bool round;

  /// A black badge, for pale icons (a die's, a spell's).
  final bool darkBadge;

  /// A clan's own banner, hung from the top edge at the right as a bookmark.
  final Widget? flag;

  /// A longer text (rules 10's cards): a size down, a line more.
  final bool small;

  /// What a purse or a supplies card holds, drawn as icons and numbers instead
  /// of words (v2.10.414): each entry an icon and how many; a count of one
  /// shows the icon alone unless the entry asks for it ([always]: supplies
  /// holding both kinds, so "flask x2 antidote" never reads as two antidotes).
  final List<({Widget icon, int count, bool always})>? contents;

  /// A note of two lines (a gift's standing and its health line): the text
  /// above it steps down a size and may take four lines, so nothing is cut.
  bool get _longNote => note != null && note!.contains('\n');

  /// The details take a larger share of the card (the art a smaller one) for
  /// a note of two lines or a warning note (#1861): the dice above it keep
  /// their size.
  bool get _roomy => _longNote || (note != null && noteColor != null);

  /// The words under an effect line: smaller, dimmer, in italics.
  TextStyle _wordsStyle(Color ink) => inkProse(
        small ? 7.5 : 8,
        ink.withValues(alpha: 0.72),
      ).copyWith(fontStyle: FontStyle.italic);

  @override
  Widget build(BuildContext context) => NoWeather(
        child: towerPrintCardsOn && printOk && _printFamily != null
            ? _print(context)
            : _build(context),
      );

  /// The family of the print card's gesture, null for the cards that keep
  /// their own look (a clan's gift, a stat point, a rare, a fuse).
  String? get _printFamily => switch (style) {
        TowerCardStyle.gear => 'gear',
        TowerCardStyle.skill || TowerCardStyle.rankUp => 'skill',
        TowerCardStyle.spell => 'spell',
        TowerCardStyle.bundle => 'supplies',
        TowerCardStyle.purse => 'purse',
        TowerCardStyle.die => 'die',
        _ => null,
      };

  Widget _print(BuildContext context) {
    final family = _printFamily!;
    // "Damage 9" / "Damage 14 -> 18 . Burn 2": the first number of the first
    // part, and its word (one number and one word on the card).
    ({String value, String word})? fromPower() {
      final p = power;
      if (p == null || p.trim().isEmpty) return null;
      final first = p.split('\u00b7').first.trim();
      final m =
          RegExp(r'^(.*?)\s*(\d+(?:\s*\u2192\s*\d+)?)(.*)$').firstMatch(first);
      if (m == null) return null;
      var word = m.group(1)!.replaceAll(RegExp(r'[\s:,]+$'), '');
      if (word.isEmpty) {
        word =
            m.group(3)!.replaceAll(RegExp(r'^[\s:,x]+'), '').split(',').first;
      }
      if (word.isEmpty) return null;
      return (word: word, value: m.group(2)!.trim());
    }

    // The two main numbers (ATQ, ARM...), not the resistances: those are in
    // the sheet.
    final short = [
      for (final st in stats)
        if (st.label.length <= 4) st,
    ];
    final fromStats = [
      for (final st in (short.isEmpty ? stats : short).take(2))
        (value: st.value, word: st.label),
    ];
    var numbers = fromStats.isNotEmpty
        ? fromStats
        : [if (fromPower() != null) fromPower()!];
    final isDie = family == 'die';
    final isPurse = family == 'purse';
    // A purse's name is its number ("12 pieces"): the number large, its word
    // under it, no name.
    final purse = isPurse ? RegExp(r'^(\d+)\s*(.*)$').firstMatch(name) : null;
    if (purse != null) {
      numbers = [(value: purse.group(1)!, word: purse.group(2)!)];
    }
    final item = art ??
        Image.asset(
          vignette,
          fit: BoxFit.contain,
          filterQuality: FilterQuality.none,
          errorBuilder: (_, __, ___) => const SizedBox.shrink(),
        );
    final cover = HandCardCover.maybeOf(context);
    final wide = family == 'die' || family == 'purse' || family == 'supplies';
    // A short whole line or nothing: the sheet tells the rest.
    final line = (printLine ?? text).trim();
    final shortLine =
        line.isNotEmpty && line.length <= 34 && !line.contains('\n')
            ? line
            : null;
    return TowerPrintCard(
      chip: clanChip ?? nudge,
      chipBanner: clanBannerId,
      cost: cost,
      numberKey:
          stats.isEmpty && power != null ? const Key('tower_card_power') : null,
      itemSize: bigArt
          ? 192
          : family == 'skill' || family == 'spell'
              ? 128
              : 160,
      itemWidth: wide || bigArt ? 192 : null,
      outline:
          family == 'die' || family == 'purse' || family == 'supplies' ? 5 : 3,
      outlineInk: family == 'spell',
      bigNumber: purse != null,
      coverLeft: cover?.left ?? 0,
      coverRight: cover?.right ?? 0,
      shape: towerPrintShapes[family == 'gear' ? printType : family],
      slot: kind,
      name: purse != null ? '' : name,
      item: item,
      rarity: rarity,
      numbers: isDie || (contents != null && !isPurse) ? const [] : numbers,
      below: contents != null && !isPurse
          ? KeyedSubtree(
              key: const Key('tower_card_contents'),
              child: _PrintContents(contents!),
            )
          : isDie
              ? Text(
                  text,
                  style: const TextStyle(
                    fontFamily: 'Spectral',
                    fontSize: 56,
                    fontWeight: FontWeight.w700,
                    height: 1,
                    color: towerPrintInk,
                    decoration: TextDecoration.none,
                  ),
                )
              : null,
      lines: numbers.isEmpty && (contents == null || isPurse) && !isDie
          ? shortLine
          : null,
    );
  }

  Widget _build(BuildContext context) {
    final look = _lookOf(style);
    // The details part's ink: the panel's own when it has one.
    final ink = panel?.ink ?? look.ink;
    const radius = 10.0;
    // A big text setting gives the words a larger share of the card and the
    // picture a smaller one.
    final big = MediaQuery.textScalerOf(context).scale(10) / 10 > 1.15;
    final cover = HandCardCover.maybeOf(context);
    final coverL = cover?.left ?? 0.0, coverR = cover?.right ?? 0.0;
    // A resting card in a hand: no kind word, no lore under the effect (the
    // picture and the frame say the kind; the card in hand says the rest).
    final atRest = cover?.rest ?? false;
    final body = Column(
      children: [
        if (hue != null) Container(height: 5, color: hue),
        Expanded(
          flex: big ? (_roomy ? 5 : 6) : (_roomy ? 7 : 9),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (ground != null)
                Image.asset(
                  ground!,
                  fit: BoxFit.cover,
                  filterQuality: FilterQuality.none,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                ),
              art ??
                  Image.asset(
                    vignette,
                    fit: BoxFit.cover,
                    filterQuality: FilterQuality.none,
                    errorBuilder: (_, __, ___) =>
                        const ColoredBox(color: inkDark),
                  ),
              // No corner badge (the user, 2.10.520: it said nothing the card
              // does not): the picture takes the corner; the kind is read out.
              Semantics(label: kind),
              if (stamp != null)
                Positioned(
                  right: 5,
                  top: flag == null ? 5 : null,
                  bottom: flag == null ? null : 5,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: inkGold,
                      border: Border.all(color: inkBlack, width: 1.5),
                    ),
                    child: Text(
                      stamp!,
                      style: inkDisplay(13, inkBlack, height: 1.05),
                    ),
                  ),
                ),
            ],
          ),
        ),
        Container(
          color: look.band,
          width: double.infinity,
          // In a hand, the name keeps to what its neighbours leave of the card
          // and may take a third line there (2.10.519).
          padding: EdgeInsets.fromLTRB(
            4 + coverL * towerStyledCardWidth,
            4,
            4 + coverR * towerStyledCardWidth,
            4,
          ),
          // Whole words, shrunk before one would break in a narrow strip.
          child: FitWordsText(
            name,
            textAlign: TextAlign.center,
            maxLines: coverL + coverR > 0 ? 3 : 2,
            minScale: 0.6,
            style: inkDisplay(11.5, look.bandInk, height: 1.05),
          ),
        ),
        Expanded(
          flex: (_roomy || (small && panel != null)) ? 10 : 8,
          // The panel spans the card's whole width, whatever its words take
          // (a resting card's shorter words left a strip of stock each side).
          child: SizedBox(
            width: double.infinity,
            child: DecoratedBox(
              decoration: panel == null
                  ? const BoxDecoration()
                  : BoxDecoration(
                      image: DecorationImage(
                        image: AssetImage(panel!.asset),
                        fit: BoxFit.fill,
                        filterQuality: FilterQuality.none,
                      ),
                    ),
              child: Padding(
                // On a panel the text keeps to Art's safe area (about 8 px in from
                // the sides and 6 from the top and bottom, in the panel's 96 px);
                // the kind word clears the parchment's top frame (it was cut).
                padding: panel == null
                    ? const EdgeInsets.fromLTRB(6, 7, 6, 8)
                    : panel!.padding,
                child: LayoutBuilder(
                  builder: (context, box) {
                    final Widget words = contents != null
                        ? Center(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: _ContentsRow(contents!, ink),
                            ),
                          )
                        : stats.isNotEmpty
                            ? _StatRows(stats, statsMore, ink)
                            // The words shrink, then give lines up with an ellipsis, to
                            // stay inside their box: at French 320 with the text
                            // setting at 1.3x they ran under the standing line below.
                            : FitWordsText(
                                text,
                                textAlign: TextAlign.center,
                                fitHeight: true,
                                intrinsicSafe: true,
                                minScale: 0.7,
                                maxLines: note == null
                                    ? (small ? 7 : 5)
                                    : (_longNote ? 4 : 3),
                                // Under an effect line the words are its
                                // colour: smaller, dimmer, in italics.
                                style: power != null
                                    ? _wordsStyle(ink)
                                    : inkProse(
                                        small ? 8 : (_longNote ? 8.5 : 9.5),
                                        ink,
                                      ),
                              );
                    return Column(
                      children: [
                        if (!atRest)
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (kindIcon != null) ...[
                                kindIcon!,
                                const SizedBox(width: 3),
                              ],
                              Flexible(
                                child: Text(
                                  kind.toUpperCase(),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: inkProse(
                                    8,
                                    ink.withValues(alpha: 0.75),
                                  ).copyWith(
                                    letterSpacing: small ? 0.2 : 0.6,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        if (!atRest) SizedBox(height: small ? 0 : 2),
                        if (faces != null) ...[
                          Text(
                            text,
                            textAlign: TextAlign.center,
                            style: inkDisplay(15, ink, height: 1.05),
                          ),
                          const SizedBox(height: 4),
                          Expanded(
                            child: Center(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: faces,
                              ),
                            ),
                          ),
                        ] else if (power != null)
                          // The effect first, on its own lines: a long one (an oath's
                          // gain, a fusion's parts) a size down, so it is read whole.
                          // It shares the card's room with the words and takes only the
                          // whole lines that fit (a short panel with a note under it
                          // overflowed by a few px), the words what it leaves.
                          Expanded(
                            child: LayoutBuilder(
                              builder: (context, room) {
                                final scaler = MediaQuery.textScalerOf(context);
                                final (
                                  :size,
                                  :lines,
                                  height: taken,
                                ) = towerPowerFit(
                                  power!,
                                  room.maxWidth,
                                  room.maxHeight - 2,
                                  scaler,
                                  small: small,
                                  page: DefaultTextStyle.of(context).style,
                                );
                                if (lines < 1) return words;
                                // The words give way when less than one whole line of
                                // them is left under the effect (#1941: a two-line
                                // effect put the italic line over the oath's row).
                                final left = room.maxHeight - 2 - taken;
                                final wordLine = _lineHeight(
                                  DefaultTextStyle.of(context)
                                      .style
                                      .merge(_wordsStyle(ink)),
                                  scaler,
                                );
                                final roomForWords =
                                    left >= wordLine && !atRest;
                                return Column(
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 2),
                                      child: Text(
                                        power!,
                                        key: const Key('tower_card_power'),
                                        textAlign: TextAlign.center,
                                        maxLines: lines,
                                        overflow: TextOverflow.ellipsis,
                                        style: _powerStyle(size, ink),
                                      ),
                                    ),
                                    if (roomForWords) Expanded(child: words),
                                  ],
                                );
                              },
                            ),
                          ),
                        if (faces != null || power == null)
                          Expanded(child: words),
                        if (note != null)
                          Padding(
                            padding: EdgeInsets.only(
                              top: noteColor == null ? 0 : 6,
                              bottom: 3,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                if (noteIcon != null) ...[
                                  noteIcon!,
                                  const SizedBox(width: 3),
                                ],
                                Flexible(
                                  child: notePips == null
                                      ? Text(
                                          note!,
                                          textAlign: TextAlign.center,
                                          maxLines: _longNote ? 3 : 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: inkProse(
                                            8,
                                            noteColor ??
                                                ink.withValues(alpha: 0.85),
                                          ),
                                        )
                                      : Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            TowerOathPips(
                                              word: notePips!.word,
                                              now: notePips!.now,
                                              gain: notePips!.gain,
                                              max: notePips!.max,
                                              color: ink.withValues(
                                                alpha: 0.85,
                                              ),
                                            ),
                                            if (_longNote)
                                              Text(
                                                note!
                                                    .split('\n')
                                                    .skip(1)
                                                    .join('\n'),
                                                textAlign: TextAlign.center,
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                                style: inkProse(
                                                  8,
                                                  ink.withValues(alpha: 0.85),
                                                ),
                                              ),
                                          ],
                                        ),
                                ),
                              ],
                            ),
                          ),
                        if (cost != null)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 3),
                            child: Text(
                              cost!,
                              key: const Key('tower_card_cost'),
                              textAlign: TextAlign.center,
                              style: inkProse(
                                10,
                                inkRed,
                              ).copyWith(fontWeight: FontWeight.w800),
                            ),
                          ),
                        if (nudge != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              border: Border.all(color: ink, width: 1.2),
                              borderRadius: BorderRadius.circular(9),
                            ),
                            child: Text(
                              nudge!,
                              style: inkProse(
                                9.5,
                                ink,
                              ).copyWith(fontWeight: FontWeight.w800),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ],
    );
    return SizedBox(
      width: towerStyledCardWidth,
      height: towerStyledCardHeight,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(radius),
            child: Padding(
              padding: EdgeInsets.all(look.edgeWidth),
              child: ColoredBox(color: look.stock, child: body),
            ),
          ),
          IgnorePointer(
            child: CustomPaint(painter: _EdgePainter(look, radius)),
          ),
          // The clan's banner, a bookmark hanging from the top edge.
          if (flag != null)
            Positioned(
              top: look.edgeWidth,
              right: 10,
              child: Container(
                width: 28,
                height: 52,
                decoration: BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                      color: inkBlack.withValues(alpha: 0.6),
                      blurRadius: 3,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: ClipRect(
                  child: FittedBox(
                    fit: BoxFit.cover,
                    alignment: Alignment.topCenter,
                    child: flag,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// One number of a piece of gear on its card: "ATK" 2, and how much better
/// (+1, green) or worse (-1, red) it is than the piece worn.
class TowerCardStat {
  const TowerCardStat(this.label, this.value, this.delta);
  final String label;
  final String value;

  /// Null with nothing worn to compare with.
  final int? delta;
}

class _StatRows extends StatelessWidget {
  const _StatRows(this.stats, this.more, this.ink);
  final List<TowerCardStat> stats;
  final int more;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final s in stats)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 1),
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: '${s.label} ${s.value}'),
                      if (s.delta != null && s.delta != 0)
                        TextSpan(
                          text:
                              ' ${s.delta! > 0 ? '+' : '\u2212'}${s.delta!.abs()}',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: s.delta! > 0 ? Palette.goodStrong : inkRed,
                          ),
                        ),
                    ],
                  ),
                  style: inkProse(9.5, ink),
                ),
              ),
            if (more > 0)
              Text('+$more', style: inkProse(9, ink.withValues(alpha: 0.7))),
          ],
        ),
      ),
    );
  }
}

class _EdgePainter extends CustomPainter {
  _EdgePainter(this.look, this.radius);
  final _Look look;
  final double radius;

  @override
  void paint(Canvas canvas, Size s) {
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & s,
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..color = look.edge
      ..strokeWidth = look.edgeWidth * 2; // half is clipped
    canvas.save();
    canvas.clipPath(path);
    if (look.dashed) {
      for (final m in path.computeMetrics()) {
        var d = 0.0;
        while (d < m.length) {
          canvas.drawPath(m.extractPath(d, d + 5), p);
          d += 8;
        }
      }
    } else {
      canvas.drawPath(path, p);
    }
    if (look.twin) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(5, 5, s.width - 10, s.height - 10),
          const Radius.circular(6),
        ),
        Paint()
          ..style = PaintingStyle.stroke
          ..color = look.edge.withValues(alpha: 0.7)
          ..strokeWidth = 1,
      );
    }
    if (look.rivets) {
      final dark = Paint()..color = inkBlack;
      final light = Paint()..color = inkGrey;
      for (final o in [
        const Offset(7, 7),
        Offset(s.width - 7, 7),
        Offset(7, s.height - 7),
        Offset(s.width - 7, s.height - 7),
      ]) {
        canvas.drawCircle(o, 3, dark);
        canvas.drawCircle(o.translate(-0.7, -0.7), 1.2, light);
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_EdgePainter old) => false;
}

/// The back of a card, for the gamble card dealt face down: black stock, the
/// paper frame of the Die card, a paper hairline inside it, concentric
/// diamonds in paper and red, and the red wax seal at the heart. It has no
/// words. [band] is a coloured edge band across the top (the hint of a hero
/// who reads it: gold for a lucky card, red for a bad one); [name] a small
/// paper plate at the foot (a hero who reads what it is).
class TowerCardBack extends StatelessWidget {
  const TowerCardBack({
    super.key,
    this.band,
    this.name,
    this.height = towerStyledCardHeight,
    this.emblem,
    this.tier = 0,
    this.halo = true,
  });

  /// The rarity of what is behind it (a pouch's chest tier): a smoky halo
  /// round the back ([TowerHalo]); none for the common.
  final int tier;

  /// Whether the back draws its own halo (a row of backs draws theirs under
  /// the whole row, so no back's smoke falls on its neighbour).
  final bool halo;

  final Color? band;
  final String? name;

  /// The card's height: taller than a face (the pouches' backs). The pattern
  /// keeps its rings and adds more to fill the room; it is never stretched.
  final double height;

  /// Drawn at the heart in place of the red seal (a pouch's emblem).
  final Widget? emblem;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
        valueListenable: towerTattooBack,
        builder: (context, tattoo, _) => halo
            ? TowerHalo(index: tier, radius: 10, child: _card(tattoo))
            : _card(tattoo),
      );

  Widget _card(bool tattoo) => SizedBox(
        width: towerStyledCardWidth,
        height: height,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: inkBlack,
            border: Border.all(color: inkPaper, width: 1.5),
            borderRadius: BorderRadius.circular(10),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8.5),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Padding(
                  padding: const EdgeInsets.all(7),
                  child: tattoo
                      ? ClipRect(
                          child: TowerTattooBack(size: Size(108, height - 14)),
                        )
                      : DecoratedBox(
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: inkPaper.withValues(alpha: 0.9),
                              width: 1,
                            ),
                          ),
                          child: ClipRect(
                            child: CustomPaint(
                              painter: _DiamondsPainter(
                                rings: _diamondRings(height - 14),
                              ),
                              size: Size(108, height - 14),
                            ),
                          ),
                        ),
                ),
                Center(
                  // On the tattoo the picture is smaller, so the band shows
                  // down its sides.
                  child: (emblem == null || !tattoo)
                      ? emblem
                      : Transform.scale(scale: 0.74, child: emblem),
                ),
                if (emblem == null)
                  Center(
                    child: emblem ??
                        Image.asset(
                          towerCardSealBlank,
                          width: 56,
                          height: 56,
                          fit: BoxFit.fill,
                          filterQuality: FilterQuality.none,
                        ),
                  ),
                if (band != null && !tattoo)
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: Container(height: 9, color: band),
                  ),
                if (name != null)
                  Positioned(
                    left: 7,
                    right: 7,
                    bottom: 7,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      color: inkPaper,
                      alignment: Alignment.center,
                      child: Text(
                        name!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: inkDisplay(11.5, inkOnPaper, height: 1.05),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
}

/// How many rings of diamonds fill a pattern box [boxHeight] tall: 6 on a
/// card face's, more on a taller back (the same rings, then outward).
int _diamondRings(double boxHeight) =>
    math.max(6, (boxHeight / 2 / (187 * 0.17 * 0.62)).ceil());

/// Concentric diamonds, paper and red on black, the same top to bottom. A ring
/// is always the same shape (the card face's 108 x 187 box), whatever the
/// card's height: a taller card has more of them.
class _DiamondsPainter extends CustomPainter {
  const _DiamondsPainter({this.rings = 6});

  final int rings;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    for (var i = 1; i <= rings; i++) {
      final k = i * 0.17;
      final path = Path()
        ..moveTo(c.dx, c.dy - 187 * k * 0.62)
        ..lineTo(c.dx + 108 * k * 0.72, c.dy)
        ..lineTo(c.dx, c.dy + 187 * k * 0.62)
        ..lineTo(c.dx - 108 * k * 0.72, c.dy)
        ..close();
      canvas.drawPath(path, line..color = i.isEven ? inkRed : inkPaper);
    }
  }

  @override
  bool shouldRepaint(_DiamondsPainter old) => old.rings != rings;
}

/// The icons-and-numbers row of a purse or a supplies card: an icon, then
/// "×n" in the prose face (the pixel face reads digits badly) when n is
/// above one.
class _ContentsRow extends StatelessWidget {
  const _ContentsRow(this.entries, this.ink);

  final List<({Widget icon, int count, bool always})> entries;
  final Color ink;

  @override
  Widget build(BuildContext context) => Row(
        key: const Key('tower_card_contents'),
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < entries.length; i++) ...[
            if (i > 0) const SizedBox(width: 10),
            entries[i].icon,
            if (entries[i].count > 1 || entries[i].always) ...[
              const SizedBox(width: 3),
              Text(
                '×${entries[i].count}',
                style: inkProse(15, ink).copyWith(fontWeight: FontWeight.w700),
              ),
            ],
          ],
        ],
      );
}

/// What a supplies card holds, for the print card: each icon with its count
/// large beside it (no times sign).
class _PrintContents extends StatelessWidget {
  const _PrintContents(this.entries);
  final List<({Widget icon, int count, bool always})> entries;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final e in entries)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Transform.scale(scale: 1.7, child: e.icon),
                  if (e.count > 1 || e.always) ...[
                    const SizedBox(width: 14),
                    Text(
                      '${e.count}',
                      style: const TextStyle(
                        fontFamily: 'Spectral',
                        fontSize: 40,
                        fontWeight: FontWeight.w700,
                        height: 1,
                        color: towerPrintInk,
                        decoration: TextDecoration.none,
                      ),
                    ),
                  ],
                ],
              ),
            ),
        ],
      );
}
