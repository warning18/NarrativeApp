// The clan offer's gifts (UX, the user's call "build the clan offer, use tiers
// and add epic and legendary"): what is NEW is a card in a fanned hand, what
// RAISES something the hero already has (an ascension, a perk rank, a
// specialisation's rank II or upgrade) is a row under the hand. The frames are
// Art's PixelLab tiers (assets/visuals/cards/): iron, bronze, silver with a
// blue gem, gilded with purple gems, gold with a crown of rays. The clan's
// colour stays on the name band and the banner.
//
// These widgets only draw. What a card says, which gift is picked and what a
// tap does stay with the offer dialog (offer_dialog.dart).
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/offers.dart';
import '../data/signs.dart' show SignRarity;
import '../combat/dice_faces.dart' show SkillRarity;
import '../combat/spec_variants.dart' show SpecVariantInfo, SpecVariantKind;
import '../theme/motion.dart';
import '../theme/palette.dart';
import '../theme/pixel_chip.dart';
import '../theme/stitched_ink.dart';
import '../screens/tower/tower_swipe_card.dart';
import 'pixel_banner.dart';

/// A card's tier: the frame, the plate and the backdrop it wears.
enum CardTier { common, uncommon, rare, epic, legendary }

/// The tier of a skill's own rarity.
CardTier tierOfSkill(SkillRarity r) => switch (r) {
      SkillRarity.common => CardTier.common,
      SkillRarity.uncommon => CardTier.uncommon,
      SkillRarity.rare => CardTier.rare,
      SkillRarity.epic => CardTier.epic,
      SkillRarity.legendary => CardTier.legendary,
    };

/// The tier of any other gift, from the rarity the offer gave it (signs'
/// scale: common, rare, epic, heroic).
CardTier tierOfGiftRarity(SignRarity r) => switch (r) {
      SignRarity.common => CardTier.common,
      SignRarity.rare => CardTier.rare,
      SignRarity.epic => CardTier.epic,
      SignRarity.heroic => CardTier.legendary,
    };

/// Whether [gift] raises something the hero already has (a row under the hand)
/// rather than being new (a card in it): an ascension, a perk rank, a
/// specialisation's rank II or upgrade.
bool giftRaises(
  OfferGift gift, {
  required Map<String, dynamic> skills,
  required Map<String, SpecVariantInfo> specVariants,
}) {
  switch (gift.kind) {
    case GiftKind.perk:
      return true;
    case GiftKind.skill:
      final skill = skills[gift.id];
      return skill is Map &&
          (skill['ascendsSkillID']?.toString() ?? '').isNotEmpty;
    case GiftKind.spec:
      final kind = specVariants[gift.id]?.kind;
      return kind == SpecVariantKind.rank || kind == SpecVariantKind.upgrade;
    case GiftKind.sign:
    case GiftKind.object:
    case GiftKind.title:
    case GiftKind.sworn:
    case GiftKind.die:
      return false;
  }
}

const Color _outline = Palette.apolloOutline;
const Color _night = Palette.apolloNight;
const Color _navy = Color(0xFF172038);
const Color _cream = Palette.apolloCream;
const Color _gold = Color(0xFFE8C170);
const Color _core = Color(0xFFF2C14E);

String _asset(String piece, CardTier tier) =>
    'assets/visuals/cards/${piece}_${tier.name}.png';

/// The card's size in dp (the frame is 104 x 172 art pixels at 2 dp each).
const double _clanCardWidth = 210;
const double _clanCardHeight = 346;

Widget _art(String path, {double? width, double? height}) => Image.asset(
      path,
      width: width,
      height: height,
      fit: BoxFit.fill,
      filterQuality: FilterQuality.none,
      gaplessPlayback: true,
      errorBuilder: (_, __, ___) => const SizedBox.shrink(),
    );

/// One gift as a card: the tier's backdrop under the clan's banner and the
/// gift's plate, the name band in the clan's colour, the tags, the first
/// standing it moves, the clan's words, the clan's name; the tier's frame over
/// it all. [lit] is the card in hand: its frame glows.
class ClanCardView extends StatelessWidget {
  const ClanCardView({
    super.key,
    required this.tier,
    required this.color,
    required this.flag,
    required this.icon,
    required this.name,
    required this.tags,
    required this.greeting,
    required this.clanName,
    this.effect,
    this.backdropId,
    this.standing,
    this.standingGood = true,
    this.lit = false,
    this.risky = false,
  });

  final CardTier tier;

  /// The clan's colour: the name band and the tint over the backdrop.
  final Color color;

  /// The clan's banner (or a plain flag), drawn at the art's left.
  final Widget flag;

  /// The gift's own picture, on the tier's plate.
  final Widget icon;
  final String name;

  /// The kind tag and the rarity chip, in a row under the band.
  final List<Widget> tags;
  final String greeting;
  final String clanName;
  final String? standing;
  final bool standingGood;
  final bool lit;
  final bool risky;

  /// What the gift does, in one line (a skill's damage or healing, an object's
  /// stats...), gold under the tags.
  final String? effect;

  /// The clan's own backdrop (`assets/visuals/cards/clans/backdrop_<id>.png`,
  /// PixelLab, in the clan's colours with a motif of its banner), in place of
  /// the tier's; null, or a clan without one, keeps the tier's.
  final String? backdropId;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final glow = lit ? _core : color;
    return SizedBox(
      width: _clanCardWidth,
      height: _clanCardHeight,
      child: DecoratedBox(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: glow.withValues(alpha: lit ? 0.6 : 0.22),
              blurRadius: lit ? 18 : 8,
            ),
          ],
        ),
        child: Stack(
          children: [
            // The card's body: the tier's backdrop with the clan's tint.
            const Positioned(
              left: 1,
              top: 1,
              right: 1,
              bottom: 1,
              child: ColoredBox(color: _navy),
            ),
            Positioned(
              left: 1,
              top: 1,
              child: _ClanBackdrop(tier: tier, color: color, id: backdropId),
            ),
            Positioned(
              left: 18,
              top: 12,
              width: 64,
              height: 128,
              child: FittedBox(fit: BoxFit.contain, child: flag),
            ),
            Positioned(
              right: 16,
              top: 36,
              width: 80,
              height: 80,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  _art(_asset('plate', tier), width: 80, height: 80),
                  icon,
                ],
              ),
            ),
            Positioned(
              left: 12,
              right: 12,
              top: 152,
              height: 30,
              child: Container(
                color: color,
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    name,
                    maxLines: 1,
                    style: const TextStyle(
                      fontFamily: InkFonts.display,
                      fontSize: 18,
                      height: 1,
                      color: _outline,
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 18,
              right: 18,
              top: 188,
              bottom: 16,
              child: Column(
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var i = 0; i < tags.length; i++) ...[
                          if (i > 0) const SizedBox(width: 4),
                          tags[i],
                        ],
                      ],
                    ),
                  ),
                  if (effect != null && effect!.isNotEmpty) ...[
                    const SizedBox(height: 5),
                    Text(
                      effect!,
                      key: const Key('offer_card_effect'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: InkFonts.system,
                        fontSize: 12,
                        height: 1.2,
                        color: _gold,
                      ),
                    ),
                  ],
                  if (standing != null) ...[
                    SizedBox(height: effect == null ? 6 : 2),
                    Text(
                      standing!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: InkFonts.system,
                        fontSize: 12,
                        height: 1.2,
                        color: standingGood ? _core : scheme.error,
                      ),
                    ),
                  ],
                  const Spacer(),
                  Container(height: 1, color: color.withValues(alpha: 0.55)),
                  const SizedBox(height: 6),
                  Text(
                    greeting.isEmpty ? '' : '“$greeting”',
                    textAlign: TextAlign.center,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: InkFonts.prose,
                      fontStyle: FontStyle.italic,
                      fontSize: 11.5,
                      height: 1.25,
                      color: _cream,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    clanName.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: InkFonts.system,
                      fontSize: 9.5,
                      color: Color.lerp(color, _cream, 0.45),
                    ),
                  ),
                ],
              ),
            ),
            // The tier's frame over it all (its centre is transparent).
            Positioned(
              left: 1,
              top: 1,
              child: _art(_asset('frame', tier), width: 208, height: 344),
            ),
          ],
        ),
      ),
    );
  }
}

/// The art zone's backdrop: the clan's own picture when it has one, else the
/// tier's under the clan's tint.
class _ClanBackdrop extends StatelessWidget {
  const _ClanBackdrop({required this.tier, required this.color, this.id});

  final CardTier tier;
  final Color color;
  final String? id;

  @override
  Widget build(BuildContext context) {
    final fallback = Stack(
      children: [
        _art(_asset('backdrop', tier), width: 208, height: 152),
        Container(
          width: 208,
          height: 152,
          color: color.withValues(alpha: 0.18),
        ),
      ],
    );
    if (id == null) return fallback;
    return Image.asset(
      'assets/visuals/cards/clans/backdrop_$id.png',
      width: 208,
      height: 152,
      fit: BoxFit.fill,
      filterQuality: FilterQuality.none,
      gaplessPlayback: true,
      errorBuilder: (_, __, ___) => fallback,
    );
  }
}

/// Pictures only (the manager's variant, 26 Dec): a resting hand of three
/// lies side by side, no card's rule under another, instead of the fan.
bool handSideBySide = false;

/// The new gifts as a fanned hand: the cards overlap a little, the [lit] one
/// rises out of the fan and comes in front. A tap on a card is [onTap]'s.
class ClanHandFan extends StatelessWidget {
  const ClanHandFan({
    super.key,
    required this.cards,
    required this.keys,
    required this.lit,
    required this.onTap,
    this.dimOthers = true,
    this.front = -1,
    this.roomy = -1,
    this.onLift,
    this.onSwipeUp,
    this.rest = _rest,
    this.names = const [],
    this.up = _up,
    this.lift = 24,
    this.spread = false,
    this.apart = false,
    this.maxHeight,
  });

  /// The Tower's clan offer (2.10.520): on a narrow hand the resting cards
  /// draw a little smaller, the side cards' lean stays inside the hand, and
  /// a card in hand pushes the others aside, each keeping a 50 dp strip.
  /// Off (the story's offers): the fan as it was.
  final bool apart;

  /// The Tower's card tables (2.10.519): the hand takes the whole width and
  /// its room ([maxHeight]); the resting cards draw as large as both allow,
  /// only their edges overlapping (a hidden edge's name plate wraps in what
  /// shows, [HandCardCover]); four cards or more lie in two rows. The hand's
  /// height stays the same whether a card is held or not.
  final bool spread;

  /// The room the hand may take (with [spread]); null: what it needs.
  final double? maxHeight;

  /// How big the card in hand draws, and how far it rises: a short phone
  /// passes less so the card in hand stays whole above the offer's buttons.
  final double up;
  final double lift;

  /// How big the resting cards draw (of a card's own size): a short phone
  /// passes a little less so the hand and its buttons fit (#1882).
  final double rest;

  /// The cards' names, left to right: read out by screen readers (which card
  /// is in front too), never drawn (the user, 2.10.519: the card in hand says
  /// its name). Empty: none.
  final List<String> names;

  /// The cards, left to right ([ClanCardView]s drawn at their own size).
  final List<Widget> cards;

  /// One key per card, for taps and for the tests.
  final List<Key> keys;

  /// The index of the card in hand, or -1.
  final int lit;
  final void Function(int index)? onTap;
  final bool dimOthers;

  /// The card drawn in front while none is in hand ([lit] -1): not lifted, not
  /// chosen.
  final int front;

  /// The card whose gap before it is widened (#1779): the card under it
  /// (a rule card beside a merge) shows more than a strip. -1: even steps.
  final int roomy;

  /// A card starts to lift under a drag, and one is swiped up to choose it.
  final void Function(int index)? onLift;
  final void Function(int index)? onSwipeUp;

  Widget _swipable(int i, Widget card) => onSwipeUp == null
      ? card
      : TowerSwipeToChoose(
          onLift: onLift == null ? null : () => onLift!(i),
          onChosen: () => onSwipeUp!(i),
          child: card,
        );

  static const double _rest = 0.66;
  static const double _up = 0.84;

  /// The hand's height: a card in hand, lifted; at rest the hand takes only
  /// what the three resting cards need (and grows, with a short ease, when
  /// one is touched), so no empty band sits above it.
  double get liftedHeight => _clanCardHeight * up + lift + 18;
  double get restHeight => _clanCardHeight * rest + 22;

  @override
  Widget build(BuildContext context) {
    if (spread) return LayoutBuilder(builder: _spreadHand);
    final n = cards.length;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: LayoutBuilder(
        builder: (context, box) {
          final width = box.maxWidth;
          // On a narrow hand the resting cards draw a little smaller, so each
          // side card keeps a strip of its own to be told apart and tapped
          // (56 dp of step, 48 dp seen at 320 wide, French, 1.3x).
          final rest = apart && n > 1
              ? math.min(
                  this.rest,
                  math.max(0.42, (width - (n - 1) * 60 - 52) / _clanCardWidth),
                )
              : this.rest;
          final restW = _clanCardWidth * rest;
          final upW = _clanCardWidth * up;
          // A side card's lean carries its top corner out by about this much:
          // the fan keeps it inside the hand, where it can still be tapped.
          final lean = !apart || n <= 1 ? 0.0 : _clanCardHeight * rest * 0.11;
          final step = n <= 1
              ? 0.0
              : ((width - restW - 2 * lean) / (n - 1)).clamp(0.0, 104.0);
          // A widened gap before [roomy], taken from the others' steps (each
          // keeps three quarters of its even step, 22 px at the least).
          var even = step, wide = step;
          if (roomy > 0 && roomy < n && n > 2) {
            final keep = math.max(22.0, step * 0.75);
            wide = math.min(restW * 0.5, step * (n - 1) - (n - 2) * keep);
            even = (step * (n - 1) - wide) / (n - 2);
            if (wide < step || even < 0) {
              wide = step;
              even = step;
            }
          }
          double at(int i) => i <= 0
              ? 0
              : even * (i - (i >= roomy && roomy > 0 ? 1 : 0)) +
                  (i >= roomy && roomy > 0 ? wide : 0);
          final total = restW + at(n - 1);
          final left0 = (width - total) / 2;
          // A card in hand: the others lean half as much and step aside, each
          // keeping a strip of its own beside it (48 dp at the least) to be
          // seen and tapped, with no names under the fan to reach a hidden
          // one (2.10.519). The card in hand is drawn a little smaller only
          // when the hand is too narrow for both.
          final held = apart && lit >= 0 && lit < n && n > 1;
          // 50 laid out, so the lean leaves 48 as drawn.
          const strip = 50.0;
          final before = held ? lit : 0, after = held ? n - 1 - lit : 0;
          final heldLean = lean / 2;
          final heldW = !held
              ? upW
              : math.min(
                  upW,
                  width -
                      (before > 0 ? heldLean + strip * before : 0) -
                      (after > 0 ? heldLean + strip * after : 0),
                );
          final heldK = heldW / _clanCardWidth;
          final heldMin = before > 0 ? heldLean + strip * before : 0.0;
          final heldMax = math.max(
            heldMin,
            width - heldW - (after > 0 ? heldLean + strip * after : 0.0),
          );
          final heldLeft = !held
              ? 0.0
              : math.min(
                  heldMax,
                  math.max(heldMin, left0 + at(lit) - (heldW - restW) / 2),
                );
          double heldSide(int i) {
            if (i < lit) {
              final s = (heldLeft - heldLean) / before;
              return heldLean + s * i;
            }
            final s = (width - heldLean - heldLeft - heldW) / after;
            return heldLeft + heldW + s * (i - lit) - restW;
          }

          Widget one(int i) {
            final isUp = lit == i;
            final k = isUp ? (held ? heldK : up) : rest;
            final centre = (n - 1) / 2;
            final angle =
                (i - centre) * 0.11 * (isUp ? 0.25 : (held ? 0.5 : 1));
            final dim = dimOthers && lit >= 0 && !isUp;
            // Inside the hand: a resting card by its own width and lean.
            final left = held
                ? (isUp ? heldLeft : heldSide(i))
                : apart
                    ? (left0 + at(i) - (isUp ? (upW - restW) / 2 : 0)).clamp(
                        isUp ? 0.0 : lean,
                        width - (isUp ? upW : restW + lean),
                      )
                    : (left0 + at(i) - (isUp ? (upW - restW) / 2 : 0)).clamp(
                        0.0,
                        width - upW,
                      );
            return AnimatedPositioned(
              key: ValueKey('hand_slot_$i'),
              duration: Motion.fast,
              curve: Curves.easeOut,
              left: left,
              bottom: isUp ? lift : 0,
              // The taps and the swipe sit inside the rotation, so the hit area
              // is the card as drawn (a rotated card used to answer where its
              // upright box was, up to ~20 px off at the fan's edge).
              child: Transform.rotate(
                angle: angle,
                alignment: Alignment.bottomCenter,
                child: AnimatedOpacity(
                  duration: Motion.fast,
                  opacity: dim ? 0.72 : 1,
                  child: _swipable(
                    i,
                    Semantics(
                      button: true,
                      selected: isUp,
                      label: i < names.length ? names[i] : null,
                      child: GestureDetector(
                        key: keys[i],
                        behavior: HitTestBehavior.opaque,
                        onTap: onTap == null ? null : () => onTap!(i),
                        child: SizedBox(
                          width: _clanCardWidth * k,
                          height: _clanCardHeight * k,
                          child: FittedBox(child: cards[i]),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }

          final top = lit >= 0 ? lit : front;
          // With a card in hand, the cards on its right lie the nearer on
          // top, so each one's strip shows beside the next.
          final order = held
              ? [
                  for (var i = 0; i < lit; i++) i,
                  for (var i = n - 1; i > lit; i--) i,
                  lit,
                ]
              : [
                  for (var i = 0; i < n; i++)
                    if (i != top) i,
                  if (top >= 0 && top < n) top,
                ];
          final hand = AnimatedContainer(
            duration: Motion.fast,
            curve: Curves.easeOut,
            height: lit >= 0 ? liftedHeight : _clanCardHeight * rest + 22,
            child: Stack(
              clipBehavior: Clip.none,
              children: [for (final i in order) one(i)],
            ),
          );
          return hand;
        },
      ),
    );
  }

  /// One card of the hand, at [w] wide, its taps and swipe on the card as
  /// drawn, [cover] what lies over its edges.
  Widget _spreadCard(
    int i,
    double w,
    double angle,
    HandCardCover cover, {
    required bool isUp,
    required bool dim,
  }) =>
      Transform.rotate(
        angle: angle,
        alignment: Alignment.bottomCenter,
        child: AnimatedOpacity(
          duration: Motion.fast,
          opacity: dim ? 0.72 : 1,
          child: _swipable(
            i,
            Semantics(
              button: true,
              selected: isUp,
              label: i < names.length ? names[i] : null,
              child: GestureDetector(
                key: keys[i],
                behavior: HitTestBehavior.opaque,
                onTap: onTap == null ? null : () => onTap!(i),
                child: SizedBox(
                  width: w,
                  height: w * _clanCardHeight / _clanCardWidth,
                  child: HandCardCover(
                    left: cover.left,
                    right: cover.right,
                    rest: !isUp,
                    child: FittedBox(child: cards[i]),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

  Widget _spreadHand(BuildContext context, BoxConstraints box) {
    final n = cards.length;
    final width = box.maxWidth;
    const ratio = _clanCardHeight / _clanCardWidth;
    const gap = 8.0, strip = 50.0, minRest = 120.0;
    final room = maxHeight ?? double.infinity;
    final held = lit >= 0 && lit < n;
    // The card in hand: [up] of a card, less if the room is short.
    var upW = _clanCardWidth * up;
    if (upW * ratio + lift > room) {
      upW = math.max(minRest, (room - lift) / ratio);
    }
    // Two rows for four cards or more, the first choice, unless one row
    // gives cards more than a tenth larger (a short room).
    final cols0 = (n + 1) ~/ 2;
    final gridW = math.min(
      (width - (cols0 - 1) * gap) / cols0,
      ((room - gap) / 2) / ratio,
    );
    final rowW = math.min((width - 8) / (n - (n - 1) * 0.3), upW * 0.86);
    final rows = n >= 4 && gridW >= rowW * 0.9;
    final List<Rect> slots;
    final double handH;
    if (!rows) {
      final width = box.maxWidth - 8;
      // One row: as large as the width allows with the side cards' edges
      // under their neighbours by about a third at most, never more than
      // the card in hand.
      final fit = n <= 1 ? width : width / (n - (n - 1) * 0.3);
      // Pictures only (handSideBySide): three cards side by side, about
      // 118 wide at 384, their frames overlapping by 6 at most.
      final side = handSideBySide && n == 3;
      final restW = side
          ? math.min(118.0, (width + 12) / 3)
          : math.min(math.min(fit, upW * 0.86), width / n * 1.4);
      final restH = restW * ratio;
      handH = math.max(restH, upW * ratio + lift);
      final total = n * restW;
      final ov = n <= 1 || total <= width ? 0.0 : (total - width) / (n - 1);
      final step = restW - ov;
      final used = restW + step * (n - 1);
      final gapW = n <= 1 || total >= width ? 0.0 : (width - total) / (n + 1);
      final left0 = total >= width ? (width - used) / 2 : gapW;
      slots = [
        for (var i = 0; i < n; i++)
          Rect.fromLTWH(
            left0 + i * (step + gapW),
            (handH - restH) / 2,
            restW,
            restH,
          ),
      ];
    } else {
      final cols = (n + 1) ~/ 2;
      final cellW = math.min(
        (width - (cols - 1) * gap) / cols,
        ((room - gap) / 2) / ratio,
      );
      final cellH = cellW * ratio;
      handH = cellH * 2 + gap;
      final left0 = (width - (cols * cellW + (cols - 1) * gap)) / 2;
      slots = [
        for (var i = 0; i < n; i++)
          Rect.fromLTWH(
            // The second row's cards centred under the first's.
            left0 +
                (i < cols ? i : (i - cols) + (cols - (n - cols)) / 2) *
                    (cellW + gap),
            i < cols ? 0 : cellH + gap,
            cellW,
            cellH,
          ),
      ];
    }
    // The card in hand: larger in its place, inside the hand; in one row
    // the others step aside, each keeping a strip of its own beside it.
    final rects = [...slots];
    if (held) {
      final s = slots[lit];
      var w = math.max(s.width, upW);
      if (!rows && n > 1) {
        final before = lit, after = n - 1 - lit;
        w = math.min(w, width - strip * before - strip * after);
        final minL = strip * before.toDouble();
        final maxL = math.max(minL, width - w - strip * after);
        final l = math.min(maxL, math.max(minL, s.center.dx - w / 2));
        final h = w * ratio;
        rects[lit] = Rect.fromLTWH(l, math.max(0, handH - h - lift), w, h);
        for (var i = 0; i < n; i++) {
          if (i == lit) continue;
          final r = slots[i];
          final x = i < lit
              ? (before == 0 ? 0.0 : l / before * i)
              : l + w + (width - l - w) / after * (i - lit) - r.width;
          rects[i] = Rect.fromLTWH(x, r.top, r.width, r.height);
        }
      } else {
        final h = w * ratio;
        final l = (s.center.dx - w / 2).clamp(0.0, math.max(0.0, width - w));
        final t = (s.center.dy - h / 2).clamp(0.0, math.max(0.0, handH - h));
        rects[lit] = Rect.fromLTWH(l.toDouble(), t.toDouble(), w, h);
      }
    }
    // Drawn left to right, the card in front (or in hand) last; with a card
    // in hand in one row, the cards on its right lie the nearer on top.
    final top = held ? lit : front;
    final order = held && !rows
        ? [
            for (var i = 0; i < lit; i++) i,
            for (var i = n - 1; i > lit; i--) i,
            lit,
          ]
        : [
            for (var i = 0; i < n; i++)
              if (i != top) i,
            if (top >= 0 && top < n) top,
          ];
    // What lies over each card's edges, as a share of its width.
    HandCardCover coverOf(int i) {
      final me = rects[i];
      var l = 0.0, r = 0.0;
      // At rest only: under a card in hand, a name may hide.
      if (!held) {
        for (final j in order.skip(order.indexOf(i) + 1)) {
          final o = rects[j];
          if (o.right <= me.left || o.left >= me.right) continue;
          if (o.top >= me.bottom || o.bottom <= me.top) continue;
          if (o.center.dx >= me.center.dx) {
            r = math.max(r, me.right - o.left);
          } else {
            l = math.max(l, o.right - me.left);
          }
        }
      }
      return HandCardCover(
        left: (l / me.width).clamp(0.0, 0.7),
        right: (r / me.width).clamp(0.0, 0.7),
        child: const SizedBox.shrink(),
      );
    }

    return SizedBox(
      height: handH,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (final i in order)
            AnimatedPositioned(
              key: ValueKey('hand_slot_$i'),
              duration: Motion.fast,
              curve: Curves.easeOut,
              left: rects[i].left,
              top: rects[i].top,
              child: _spreadCard(
                i,
                rects[i].width,
                rows || n <= 1
                    ? 0
                    : (i - (n - 1) / 2) * 0.035 * (i == lit ? 0.25 : 1),
                coverOf(i),
                isUp: i == lit,
                dim: dimOthers && held && i != lit,
              ),
            ),
        ],
      ),
    );
  }
}

/// One gift that raises something the hero has, as a row: the clan's banner at
/// the left, the gift's plate, its name, its tags, what it raises, the clan's
/// words (in full once picked). A tap picks it.
class ClanRaiseRow extends StatelessWidget {
  const ClanRaiseRow({
    super.key,
    required this.tier,
    required this.color,
    required this.flag,
    required this.icon,
    required this.name,
    required this.tags,
    required this.raises,
    required this.greeting,
    required this.clanName,
    required this.selected,
    required this.onTap,
    this.standing,
    this.standingGood = true,
  });

  final CardTier tier;
  final Color color;
  final Widget flag;
  final Widget icon;
  final String name;
  final List<Widget> tags;

  /// What it raises: "Raises Inner Fire to its ascended form."
  final String raises;
  final String greeting;
  final String clanName;
  final String? standing;
  final bool standingGood;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final frame = selected ? _core : color;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: selected ? Color.lerp(_navy, _core, 0.1) : _navy,
          shape: PixelChipBorder(
            side: BorderSide(color: frame, width: selected ? 2.5 : 1.5),
            step: 2,
            steps: 2,
          ),
          shadows: [
            if (selected)
              BoxShadow(color: _core.withValues(alpha: 0.4), blurRadius: 10),
          ],
        ),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                width: 54,
                padding: const EdgeInsets.symmetric(vertical: 4),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color.lerp(_night, color, 0.55)!,
                      Color.lerp(_night, color, 0.12)!,
                    ],
                  ),
                ),
                alignment: Alignment.center,
                child: SizedBox(
                  height: 84,
                  child: FittedBox(fit: BoxFit.contain, child: flag),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          SizedBox(
                            width: 44,
                            height: 44,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                _art(
                                  _asset('plate', tier),
                                  width: 44,
                                  height: 44,
                                ),
                                FittedBox(child: icon),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontFamily: InkFonts.display,
                                    fontSize: 16,
                                    height: 1.1,
                                    color: _cream,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Wrap(spacing: 4, runSpacing: 3, children: tags),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        raises,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: InkFonts.system,
                          fontSize: 11,
                          height: 1.2,
                          color: _gold,
                        ),
                      ),
                      if (standing != null)
                        Text(
                          standing!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: InkFonts.system,
                            fontSize: 11,
                            height: 1.2,
                            color: standingGood ? _core : scheme.error,
                          ),
                        ),
                      const SizedBox(height: 4),
                      Text(
                        '${clanName.toUpperCase()}  ·  “$greeting”',
                        maxLines: selected ? 4 : 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: InkFonts.prose,
                          fontSize: 11,
                          height: 1.25,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The clan's own banner for a card or a row: its pixel banner, or [plain]
/// (the Wayfarer's pennant) when it has none.
Widget clanCardFlag(String? bannerId, {required Widget plain}) =>
    bannerId == null
        ? plain
        : SizedBox(
            width: pixelBannerSize.width,
            height: pixelBannerSize.height,
            child: PixelBanner(id: bannerId, scale: 1),
          );

/// What lies over a card's edges in a hand, as a share of its width: the
/// card's name plate keeps to what shows (ClanHandFan.spread, 2.10.519).
class HandCardCover extends InheritedWidget {
  const HandCardCover({
    super.key,
    required this.left,
    required this.right,
    this.rest = false,
    required super.child,
  });

  final double left, right;

  /// A resting card (not the one in hand): its small print stays off.
  final bool rest;

  static HandCardCover? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<HandCardCover>();

  @override
  bool updateShouldNotify(HandCardCover old) =>
      old.left != left || old.right != right || old.rest != rest;
}
