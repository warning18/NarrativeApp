// The pouch step of a table (rules 7's pouches, tower_pouch.dart; behind
// towerPouchLive): the table's pouches shown face down, each a tall card back
// with its clan's emblem (a loot pouch its vignette); a tap opens one
// (TowerController.openPouch) and its cards come on the table as before.
// The faces keep their size; only the backs are tall.
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../widgets/fit_words_text.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/tower/tower_pouch.dart';
import '../../l10n/app_strings.dart';
import '../../l10n/app_locale.dart' show appLanguageProvider;
import '../../providers/clans_provider.dart';
import '../../widgets/ability_radar.dart' show abilityAbbrevKey;
import 'ink/ink_palette.dart';
import 'tower_offer_view.dart' show towerClanName, towerStandingLabel;
import 'tower_styled_card.dart';
import 'tower_swipe_card.dart';
import 'tower_motion.dart';
import 'tower_packet.dart';
import 'tower_pouch_tear.dart';

/// A pouch back's height, in card units (a face is [towerStyledCardHeight]):
/// taller, to use the room the faces leave under them.
const double towerPouchBackHeight = 262;

/// The loot pouches' (gear, supplies, purse, gamble) shorter back, about 72%
/// of the tall one (v2.10.410, the user's pick): a clan's pouch keeps the
/// tall back, its emblem being taller.
const double towerPouchSmallHeight = 190;

/// The height of [pouch]'s back, in card units.
double towerPouchHeightOf(TowerPouch pouch) => towerPacketsOn
    // A packet keeps its picture's shape (tower_packet.dart).
    ? towerPacketHeightFor(pouch, towerStyledCardWidth)
    : pouch.kind == TowerPouchKind.clan
        ? towerPouchBackHeight
        : towerPouchSmallHeight;

/// Whether a pouch is picked first (it lifts, its line and a Take button
/// under it) and opened by Take (v2.10.280, the user's pick: the fanned hand);
/// off, a tap opens the pouch at once, as the older tests expect.
bool towerPouchTakeOn = true;

/// Whether an opened pouch is torn apart first, with the zoom into the gap
/// (v2.10.286); off, the table moves on at once, as the older tests expect.
bool towerPouchTearOn = true;

/// The hand: how far apart the backs stand (a share of their width) and how
/// much each leans, in radians.
const double _fanSpread = 0.72;
const double _fanTilt = 0.12;

/// A packet's lean: they stand nearly upright.
const double _packetTilt = 0.04;

/// The left edge of pouch [i] in the hand.
double _handLeft(
  int i,
  BoxConstraints box,
  double width,
  double mid,
  double spread,
) =>
    box.maxWidth / 2 - width / 2 + (i - mid) * spread;

/// The words on a pouch: a clan's name, or the loot pouch's kind.
String towerPouchLabel(WidgetRef ref, TowerPouch pouch) =>
    pouch.kind == TowerPouchKind.clan
        ? towerClanName(ref, pouch.id)
        : tr(ref, 'tower_pouch_${pouch.id}');

/// The line under a pouch: a loot pouch's hint, or a clan's standing and the
/// stats its stat card can give this calling.
String towerPouchHint(
  WidgetRef ref,
  TowerPouch p,
  String professionId,
  String preferredStat, {
  String? standingLine,
  bool pace = false,
  int gearPieces = 3,
}) {
  if (p.kind != TowerPouchKind.clan) {
    // The Gear packet says how many pieces it really deals (2 for most
    // callings, 3 for a rogue or a warrior: towerDealPouch).
    return tr(ref, 'tower_pouch_${p.id}_hint').replaceAll('{n}', '$gearPieces');
  }
  final stats = [
    for (final s in p.spec?.stats ?? const <String>[])
      if (towerStatCardGives(professionId, preferredStat, s, pace: pace))
        tr(ref, abilityAbbrevKey(s)),
  ];
  final standing = standingLine ?? towerStandingLabel(ref, p.standing);
  return stats.isEmpty ? standing : '$standing\n${stats.join(' · ')}';
}

/// The pouch's colour band: the clan's, or the loot pouch's own.
Color towerPouchTint(WidgetRef ref, TowerPouch pouch) =>
    _towerPouchTint(ref, pouch);

Color _towerPouchTint(WidgetRef ref, TowerPouch pouch) {
  switch (pouch.kind) {
    case TowerPouchKind.clan:
      final f = ref.watch(factionsProvider)[pouch.id];
      return f == null ? inkGrey : Color(f.color | 0xFF000000);
    case TowerPouchKind.gear:
      return inkSlate;
    case TowerPouchKind.supplies:
      return inkSand;
    case TowerPouchKind.purse:
      return inkGold;
    case TowerPouchKind.gamble:
      return inkRed;
  }
}

/// The emblem at a pouch back's heart, 98 card units wide.
Widget _towerPouchEmblem(TowerPouch pouch) {
  Widget framed(Widget child, double height) => Container(
        width: 98,
        height: height,
        decoration: BoxDecoration(
          color: inkPaper,
          border: Border.all(color: inkBlack, width: 2),
        ),
        child: child,
      );
  Widget image(String asset) => Image.asset(
        asset,
        fit: BoxFit.fill,
        filterQuality: FilterQuality.none,
        errorBuilder: (_, __, ___) => const SizedBox.shrink(),
      );
  switch (pouch.kind) {
    case TowerPouchKind.clan:
      return framed(image('assets/visuals/tower_pouches/${pouch.id}.png'), 114);
    case TowerPouchKind.gear:
      return framed(image('assets/visuals/tower_cards/loot_equipment.png'), 66);
    case TowerPouchKind.supplies:
      return framed(image('assets/visuals/tower_cards/loot_item.png'), 66);
    case TowerPouchKind.purse:
      return framed(image('assets/visuals/tower_cards/loot_money.png'), 66);
    case TowerPouchKind.gamble:
      return framed(image('assets/visuals/tower_cards/seal_blank.png'), 66);
  }
}

/// [pouch] as its packet, [width] wide, at [open] (0 sealed, 1 open).
Widget towerPacketOf(
  WidgetRef ref,
  TowerPouch pouch,
  double width, {
  double open = 0,
}) =>
    TowerPacket(pouch: pouch, width: width, open: open);

/// One pouch's tall back, [width] logical pixels wide.
class TowerPouchBack extends ConsumerWidget {
  const TowerPouchBack({
    super.key,
    required this.pouch,
    required this.width,
    this.plate = false,
  });

  final TowerPouch pouch;
  final double width;
  final bool plate;

  /// The name is not drawn on the back (the user, 7 December 2026: the hint
  /// under it says what is inside); it stays for screen readers.
  @override
  Widget build(BuildContext context, WidgetRef ref) => Semantics(
        label: towerPouchLabel(ref, pouch),
        child: ExcludeSemantics(
          child: towerPacketsOn ? towerPacketOf(ref, pouch, width) : _back(ref),
        ),
      );

  Widget _back(WidgetRef ref) => SizedBox(
        width: width,
        height: width * towerPouchHeightOf(pouch) / towerStyledCardWidth,
        child: FittedBox(
          child: TowerCardBack(
            height: towerPouchHeightOf(pouch),
            band: _towerPouchTint(ref, pouch),
            name: plate ? towerPouchLabel(ref, pouch) : null,
            emblem: _towerPouchEmblem(pouch),
          ),
        ),
      );
}

/// The pouches of a table, side by side; a tap on one opens it. On Full the
/// pouch tapped opens (it grows and fades into the cards that follow) while
/// the others fade; the floor has already moved on to the cards, which fade in
/// under it (v2.10.120, TowerStepSwitcher).
class TowerPouchStep extends ConsumerStatefulWidget {
  const TowerPouchStep({
    super.key,
    required this.pouches,
    required this.onOpen,
    this.professionId = '',
    this.preferredStat = '',
    this.standingLine,
    this.statPace = false,
    this.gearPieces = 3,
  });

  final List<TowerPouch> pouches;
  final void Function(int index) onOpen;

  /// The hero's calling and its damage stat: a clan's stat card never gives
  /// a cleric, a mage or a ranger their own ([towerStatCardGives]), so the
  /// hint names only the stats it can give.
  final String professionId;
  final String preferredStat;

  /// The climb deals the clans' stat cards as v2.10.450 does
  /// (TowerRun.clanOathPace: towerStatCardGives's pace).
  final bool statPace;

  /// The pieces the Gear packet deals (its hint says the number).
  final int gearPieces;

  /// A clan's line under its pouch (tower_oath_line.dart): the oath's way
  /// before an oath, the rank after it; null: the pouch's own standing.
  final String Function(String clanId)? standingLine;

  @override
  ConsumerState<TowerPouchStep> createState() => _TowerPouchStepState();
}

class _TowerPouchStepState extends ConsumerState<TowerPouchStep>
    with SingleTickerProviderStateMixin {
  int _taken = -1;
  int _down = -1;

  /// The pouch lifted from the hand, waiting for Take (-1: none).
  int _picked = -1;

  /// The last tap on a pouch, to read a double tap.
  int _tapped = -1;
  DateTime _tappedAt = DateTime.fromMillisecondsSinceEpoch(0);
  static const Duration _doubleTap = Duration(milliseconds: 380);
  late final AnimationController _exit = AnimationController(
    vsync: this,
    duration: TowerMotion.tear,
  );

  @override
  void dispose() {
    _exit.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The packet's other states and the seal's halves load before a tap
    // opens one, so the opening never shows a blank packet.
    if (towerPacketsOn) towerPacketPrecache(context, widget.pouches);
  }

  void _open(int index) {
    if (_taken >= 0) return;
    if (towerPouchTearOn && TowerMotion.read(context, ref).full) {
      // The tear plays first and the zoom into its gap; the table then moves
      // on to the pouch's cards (the floor replaces this view when it does).
      _taken = index;
      _exit.forward();
      _exit.addListener(_handOff);
    } else {
      widget.onOpen(index);
    }
  }

  void _handOff() {
    if (_exit.value < TowerMotion.tearHandOff) return;
    _exit.removeListener(_handOff);
    widget.onOpen(_taken);
  }

  String _hint(WidgetRef ref, TowerPouch p) {
    final hint = towerPouchHint(
      ref,
      p,
      widget.professionId,
      widget.preferredStat,
      pace: widget.statPace,
      gearPieces: widget.gearPieces,
      standingLine: p.kind == TowerPouchKind.clan
          ? widget.standingLine?.call(p.id)
          : null,
    );
    // A clan's packet is named under it (its seal shows only the emblem).
    return towerPacketsOn && p.kind == TowerPouchKind.clan
        ? '${towerPouchLabel(ref, p)}\n$hint'
        : hint;
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(appLanguageProvider);
    final pouches = widget.pouches;
    return LayoutBuilder(
      builder: (context, box) {
        final n = pouches.length.clamp(1, 3);
        // The hand fits the column: the cards overlap by a fifth and lean, the
        // widest fits 320 px in French (the ladder takes the left side).
        // Packets: Art's pictures at twice their pixels (92 wide) when the
        // column allows, side by side, barely leaning.
        final double width;
        final double fanSpread;
        if (towerPacketsOn) {
          const packet = 2 * 46.0;
          final room = box.maxWidth - 16;
          final fit = n == 1 ? 1.0 : (room / packet - 1) / (n - 1);
          // Side by side, never hiding a ribbon: as wide as fits, at most 92.
          fanSpread = 1.04;
          width = fit >= fanSpread
              ? packet
              : (room / (1 + (n - 1) * fanSpread)).clamp(60.0, packet);
        } else {
          fanSpread = _fanSpread;
          width = ((box.maxWidth - 30) / (1 + (n - 1) * _fanSpread)).clamp(
            60.0,
            124.0,
          );
        }
        final spread = width * fanSpread;
        // The three hints read at one size: the smallest any of them needs.
        // Narrow columns (four packets on a 320 phone, French at 1.3x) start a
        // step smaller, so a long word ("d'équipement") still fits whole.
        final hintColumn = (box.maxWidth - 8) / pouches.length - 12;
        final small =
            Theme.of(context).textTheme.bodySmall ?? const TextStyle();
        final hintStyle = hintColumn < 72
            ? small.copyWith(fontSize: (small.fontSize ?? 12) * 0.8)
            : small;
        final hintScale = [
          for (final p in pouches)
            FitWordsText.bestScale(
              context,
              _hint(ref, p),
              hintStyle,
              (box.maxWidth - 8) / pouches.length - 12,
              4,
              align: TextAlign.center,
            ),
        ].fold<double>(1, math.min);
        void down(int i) => setState(() => _down = i);
        void tap(int i) {
          setState(() => _down = -1);
          // A second tap on the same pouch within a beat opens it (the user's
          // note 25, as the door's double tap of note 23).
          final now = DateTime.now();
          final again = _tapped == i && now.difference(_tappedAt) < _doubleTap;
          _tapped = i;
          _tappedAt = now;
          if (!towerPouchTakeOn || again) {
            _open(i);
          } else {
            setState(() => _picked = i);
          }
        }

        // One pouch's back, leaning from a pivot at its foot.
        Widget back(int i, double mid) => TowerSwipeToChoose(
              // A swipe up takes it, as it does a card of a table (note 25).
              onChosen: () => _open(i),
              child: GestureDetector(
                key: Key('tower_pouch_$i'),
                behavior: HitTestBehavior.opaque,
                onTapDown: (_) => down(i),
                onTapCancel: () => setState(() => _down = -1),
                onTap: () => tap(i),
                child: Transform.rotate(
                  angle: (i - mid) * (towerPacketsOn ? _packetTilt : _fanTilt),
                  alignment: Alignment.bottomCenter,
                  child: TowerPouchBack(pouch: pouches[i], width: width),
                ),
              ),
            );
        // The hint under its card (a tap on it opens the pouch too).
        Widget hint(int i) => GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => tap(i),
              child: Container(
                width: (box.maxWidth - 8) / pouches.length - 8,
                // At least 8 dp between two packets' words, on a soft ink
                // ground so a lamp or a door behind never muddles them.
                margin: const EdgeInsets.symmetric(horizontal: 4),
                padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
                decoration: towerPacketsOn
                    ? BoxDecoration(
                        color: inkBlack.withValues(alpha: 0.55),
                        borderRadius: BorderRadius.circular(4),
                      )
                    : null,
                child: FitWordsText(
                  _hint(ref, pouches[i]),
                  textAlign: TextAlign.center,
                  maxLines: 4,
                  scale: hintScale,
                  style: hintStyle.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            );
        return AnimatedBuilder(
          animation: _exit,
          builder: (context, _) {
            final mid = (pouches.length - 1) / 2;
            final cardHeight = width *
                pouches.map(towerPouchHeightOf).reduce(math.max) /
                towerStyledCardWidth;
            // The linear value: the tear and the fall have their own curves.
            final v = _exit.value;
            Widget fade(int i, Widget child) {
              if (_taken < 0) return child;
              if (i == _taken) {
                // A packet opens: its seal breaks, the flap lifts, the cards
                // rise (tower_packet.dart); the old pouch tears.
                return KeyedSubtree(
                  key: const Key('tower_pouch_tear'),
                  child: towerPacketsOn
                      ? Transform.rotate(
                          angle: (i - (pouches.length - 1) / 2) *
                              (towerPacketsOn ? _packetTilt : _fanTilt),
                          alignment: Alignment.bottomCenter,
                          child: towerPacketOf(
                            ref,
                            pouches[i],
                            width,
                            open: (v / TowerMotion.tearHandOff).clamp(0.0, 1.0),
                          ),
                        )
                      : TowerPouchTear(t: v, seed: i, child: child),
                );
              }
              // The others fall away at the same time, leaning off.
              final f = Curves.easeIn.transform((v / 0.7).clamp(0.0, 1.0));
              return Opacity(
                opacity: (1 - f).clamp(0.0, 1.0),
                child: Transform.translate(
                  offset: Offset(
                    (i - _taken).sign * width * 0.3 * f,
                    cardHeight * 1.4 * f,
                  ),
                  child: Transform.rotate(
                    angle: (i - _taken).sign * 0.3 * f,
                    child: child,
                  ),
                ),
              );
            }

            // The zoom into the gap, then out through it to the offer's cards.
            final zoomFrom = towerPacketsOn ? 0.6 : 0.35;
            final zoom = Curves.easeIn.transform(
              ((v - zoomFrom) / (1 - zoomFrom)).clamp(0.0, 1.0),
            );
            final tornCentre = _taken < 0
                ? 0.0
                : (_handLeft(_taken, box, width, mid, spread) + width / 2) /
                        box.maxWidth *
                        2 -
                    1;

            // A held hand: the backs overlap and lean, the one under the finger
            // lifts and is drawn last; the hints stand level under them.
            final lift = towerPouchTakeOn && _picked >= 0;
            final front = lift ? _picked : _down;
            final order = [
              for (var k = 0; k < pouches.length; k++)
                if (k != front) k,
              if (front >= 0) front,
            ];
            // The lifted pouch comes forward, a little bigger and level; the
            // others lean away and dim.
            const liftScale = 1.16;
            // Room above the hand for the lifted pouch to grow into.
            final pad = towerPouchTakeOn ? cardHeight * (liftScale - 1) : 0.0;
            Widget place(int i) {
              final base = _handLeft(i, box, width, mid, spread);
              if (!lift) {
                return Positioned(
                  key: ValueKey('pouch_slot_$i'),
                  left: base,
                  top: pad + (i == _down ? 0 : 10 + (i - mid).abs() * 5),
                  child: fade(i, back(i, mid)),
                );
              }
              if (i == _picked) {
                return Positioned(
                  key: ValueKey('pouch_slot_$i'),
                  left: base,
                  top: pad,
                  child: fade(
                    i,
                    Transform.scale(
                      scale: liftScale,
                      alignment: Alignment.bottomCenter,
                      child: TowerSwipeToChoose(
                        onChosen: () => _open(i),
                        child: GestureDetector(
                          key: Key('tower_pouch_$i'),
                          behavior: HitTestBehavior.opaque,
                          onTap: () => tap(i),
                          child: TowerPouchBack(
                            pouch: pouches[i],
                            width: width,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }
              return Positioned(
                key: ValueKey('pouch_slot_$i'),
                left: base + (i - _picked).sign * spread * 0.22,
                top: pad + 10 + (i - mid).abs() * 5 + cardHeight * 0.1,
                child: fade(i, Opacity(opacity: 0.55, child: back(i, mid))),
              );
            }

            // The gap fills with dark as the zoom reaches it: the cards of the
            // offer come out of it.
            final veil = _taken < 0 ? 0.0 : ((v - 0.45) / 0.37).clamp(0.0, 1.0);
            return Stack(
              clipBehavior: Clip.none,
              children: [
                Transform.scale(
                  scale: 1 + 2.6 * zoom,
                  alignment: Alignment(tornCentre, -0.4),
                  child: SizedBox(
                    width: box.maxWidth,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: box.maxWidth,
                          height: cardHeight + pad + 24,
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [for (final i in order) place(i)],
                          ),
                        ),
                        const SizedBox(height: 4),
                        if (!towerPouchTakeOn || towerPacketsOn)
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              for (var i = 0; i < pouches.length; i++)
                                towerPacketsOn
                                    // The contents under each packet leave as
                                    // one opens.
                                    ? Opacity(
                                        opacity: _taken < 0
                                            ? 1
                                            : (1 - v * 3).clamp(0.0, 1.0),
                                        child: hint(i),
                                      )
                                    : fade(i, hint(i)),
                            ],
                          ),
                        if (towerPouchTakeOn)
                          Opacity(
                            // The line and Take leave as the card tears.
                            opacity:
                                _taken < 0 ? 1 : (1 - v * 3).clamp(0.0, 1.0),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SizedBox(
                                  height: towerPacketsOn ? 10 : 62,
                                  child: _picked < 0 || towerPacketsOn
                                      ? null
                                      : Center(
                                          child: FitWordsText(
                                            _hint(ref, pouches[_picked]),
                                            key: const Key('tower_pouch_line'),
                                            textAlign: TextAlign.center,
                                            maxLines: 4,
                                            scale: hintScale,
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall
                                                ?.copyWith(
                                                  color: Theme.of(context)
                                                      .colorScheme
                                                      .onSurfaceVariant,
                                                ),
                                          ),
                                        ),
                                ),
                                FilledButton(
                                  key: const Key('tower_pouch_take'),
                                  style: FilledButton.styleFrom(
                                    backgroundColor: inkRed,
                                    foregroundColor: inkPaper,
                                    minimumSize: const Size(160, 44),
                                  ),
                                  onPressed:
                                      _picked < 0 ? null : () => _open(_picked),
                                  child: Text(tr(ref, 'tower_pouch_take')),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                // A tap while a packet opens skips to its cards.
                if (_taken >= 0)
                  Positioned.fill(
                    child: GestureDetector(
                      key: const Key('tower_pouch_skip'),
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        if (_exit.value < TowerMotion.tearHandOff) {
                          _exit.value = TowerMotion.tearHandOff;
                        }
                      },
                    ),
                  ),
                if (veil > 0)
                  Positioned(
                    left: -box.maxWidth,
                    right: -box.maxWidth,
                    top: -1200,
                    bottom: -1200,
                    child: IgnorePointer(
                      child: ColoredBox(
                        color: Colors.black.withValues(alpha: veil),
                      ),
                    ),
                  ),
              ],
            );
          },
        );
      },
    );
  }
}
