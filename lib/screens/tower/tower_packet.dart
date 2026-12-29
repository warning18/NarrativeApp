// The packs of the pouch step: Art's medieval packs (a gear satchel, a
// supplies sack, a purse, a gamble pouch, each also with the gold seal in the
// Descent), tied with a cord. Opening one unlaces it: the cord is pulled taut,
// the knot comes undone, the mouth unfolds and opens, the cards rise out of it
// and the empty pack slumps (assets/visuals/tower_packets/, one picture per
// state; the mouth is two layers, the inside behind the cards and the lip in
// front). A tap skips it (tower_pouch_step.dart).
import 'package:flutter/material.dart';

import '../../data/tower/tower_pouch.dart';
import '../../data/tower/tower_run.dart' show TowerMode, TowerRun;

/// Whether the pouch step deals packets (the user's pick A) instead of the
/// tall card backs.
bool towerPacketsOn = true;

/// The closed pack in art pixels: a loot pack, a clan's taller one. Every
/// frame of the opening is 46x100 and bottom-aligned with it (the mouth has
/// 12 rows of room above the closed body).
const Size towerPacketLootArt = Size(46, 88);
const Size towerPacketClanArt = Size(46, 102);
const double towerPacketOpenArtHeight = 100;

/// The row of the open pack's front lip, from the top of its 100-row frame:
/// the cards come out above it, hidden below it.
const double towerPacketLipRow = 17;

/// The card back that comes out of a pack (52x88 art pixels).
const String towerPackCardBack =
    'assets/visuals/tower_packets/pack_card_back.png';
const Size towerPackCardBackArt = Size(52, 88);

/// The clans Art drew; another clan's packet is the blank one.
const Set<String> _drawnClans = {
  'compact',
  'crows',
  'dominion',
  'mire',
  'penitents',
  'vigil',
};

/// The chest tier (ChestTier's index) from which a pack wears the gold seal:
/// Gold. One bar for every pack, so the seal always means the same thing
/// (the Manager, 28 December 2026).
const int towerPacketBetterTier = 3;

/// Whether [pouch] of [run] wears the gold seal: only in the Descent, when
/// its own cards are really dealt at Gold or better (Core's
/// [towerPouchDealtTierOf]; a Gamble or a clan's pack deal at no tier). The
/// Tower's tables are all Silver or better, so it keeps the plain packs.
bool towerPacketIsBetter(TowerRun run, TowerPouch pouch) {
  if (run.mode != TowerMode.descent) return false;
  final tier = towerPouchDealtTierOf(run, pouch);
  return tier != null && tier >= towerPacketBetterTier;
}

String _name(TowerPouch pouch) =>
    pouch.kind == TowerPouchKind.clan ? 'clan_${pouch.id}' : pouch.id;

/// The frames of an opening, in order.
enum TowerPacketFrame { closed, tautA, tautB, undone, half, open, slumped }

const Map<TowerPacketFrame, String> _frameFile = {
  TowerPacketFrame.closed: 'closed',
  TowerPacketFrame.tautA: 'taut_a',
  TowerPacketFrame.tautB: 'taut_b',
  TowerPacketFrame.undone: 'undone',
  TowerPacketFrame.half: 'half',
  TowerPacketFrame.open: 'back',
  TowerPacketFrame.slumped: 'slumped',
};

/// Whether [pouch]'s pack has an opening (a clan's has none: it keeps its
/// closed picture and the table moves on to its cards with a fade).
bool towerPacketUnlaces(TowerPouch pouch) => pouch.kind != TowerPouchKind.clan;

/// The picture of [pouch]'s pack in [frame] (for [TowerPacketFrame.open] the
/// back layer; its front lip is [towerPacketFrontAssetOf]).
String towerPacketAssetOf(
  TowerPouch pouch, [
  TowerPacketFrame frame = TowerPacketFrame.closed,
  bool better = false,
]) =>
    _asset(pouch, _frameFile[frame]!, better);

/// The lip of the open pack, drawn over the cards.
String towerPacketFrontAssetOf(TowerPouch pouch, [bool better = false]) =>
    _asset(pouch, 'front', better);

String _asset(TowerPouch pouch, String file, [bool better = false]) {
  if (pouch.kind == TowerPouchKind.clan && !_drawnClans.contains(pouch.id)) {
    return 'assets/visuals/tower_packets/packet_blank_closed.png';
  }
  // The gold seal (a gamble's and a clan's packs never wear it).
  final seal = better &&
          pouch.kind != TowerPouchKind.gamble &&
          pouch.kind != TowerPouchKind.clan
      ? '_better'
      : '';
  return 'assets/visuals/tower_packets/packet_${_name(pouch)}$seal'
      '_$file.png';
}

/// Loads [pouches]' packs in every frame of the opening ahead of it, so it
/// never shows a blank pack.
void towerPacketPrecache(
  BuildContext context,
  Iterable<TowerPouch> pouches, {
  Set<TowerPouch> better = const {},
}) {
  for (final p in pouches) {
    final files = towerPacketUnlaces(p)
        ? [..._frameFile.values, 'front']
        : const ['closed'];
    for (final file in files) {
      precacheImage(
        AssetImage(_asset(p, file, better.contains(p))),
        context,
        onError: (_, __) {},
      );
    }
  }
  precacheImage(
    const AssetImage(towerPackCardBack),
    context,
    onError: (_, __) {},
  );
}

/// The frame of the opening at [t] (0 closed, 1 over), and the shake of the
/// pack in the cord frames: pulled taut twice (a, b, a, b) with a small
/// tremble, the knot undone, the mouth half unfolded, open, then slumped.
({TowerPacketFrame frame, double shake}) towerPacketFrameAt(double t) {
  if (t < 0.10) return (frame: TowerPacketFrame.closed, shake: 0);
  if (t < 0.30) {
    final k = ((t - 0.10) / 0.05).floor();
    return (
      frame: k.isEven ? TowerPacketFrame.tautA : TowerPacketFrame.tautB,
      shake: (k.isEven ? 1.0 : -1.0),
    );
  }
  if (t < 0.36) return (frame: TowerPacketFrame.undone, shake: 0);
  if (t < 0.42) return (frame: TowerPacketFrame.half, shake: 0);
  if (t < 0.91) return (frame: TowerPacketFrame.open, shake: 0);
  return (frame: TowerPacketFrame.slumped, shake: 0);
}

/// When card [i] of the opening starts to rise, and how long it takes, as
/// shares of the opening (a third of it, then a twelfth of it apart; a fifth
/// each), so they follow its duration (TowerMotion.unlace).
double towerPacketCardStart(int i) => (0.8 + 0.13 * i) / 1.5;
const double towerPacketCardSpan = 0.3 / 1.5;

/// The closed packet's height for a width of [width], keeping its shape.
double towerPacketHeightFor(TowerPouch pouch, double width) {
  final art = pouch.kind == TowerPouchKind.clan
      ? towerPacketClanArt
      : towerPacketLootArt;
  return width * art.height / art.width;
}

/// One pack, [width] logical pixels wide, in [frame]. Its box is the closed
/// pack's; the open frames are taller and stand above it. On the open frame
/// [cards] are drawn between the inside of the mouth and its front lip.
class TowerPacket extends StatelessWidget {
  const TowerPacket({
    super.key,
    required this.pouch,
    required this.width,
    this.frame = TowerPacketFrame.closed,
    this.better = false,
    this.cards,
  });

  final TowerPouch pouch;
  final double width;
  final TowerPacketFrame frame;

  /// Wears the gold seal (towerPacketIsBetter).
  final bool better;

  /// The cards coming out of the open mouth (positioned in the pack's frame,
  /// a Stack's children, the frame's bottom-left at the origin).
  final List<Widget>? cards;

  @override
  Widget build(BuildContext context) {
    final height = towerPacketHeightFor(pouch, width);
    Widget image(String asset) => Image.asset(
          asset,
          width: width,
          fit: BoxFit.fitWidth,
          alignment: Alignment.bottomCenter,
          filterQuality: FilterQuality.none,
          gaplessPlayback: true,
          errorBuilder: (_, __, ___) => SizedBox(width: width, height: height),
        );
    final Widget shown;
    if (frame == TowerPacketFrame.open) {
      final open = width * towerPacketOpenArtHeight / 46;
      shown = SizedBox(
        width: width,
        height: open,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: image(towerPacketAssetOf(pouch, frame, better)),
            ),
            ...?cards,
            Positioned.fill(
              child: image(towerPacketFrontAssetOf(pouch, better)),
            ),
          ],
        ),
      );
    } else {
      shown = image(towerPacketAssetOf(pouch, frame, better));
    }
    return SizedBox(
      width: width,
      height: height,
      child: OverflowBox(
        alignment: Alignment.bottomCenter,
        maxHeight: double.infinity,
        child: shown,
      ),
    );
  }
}
