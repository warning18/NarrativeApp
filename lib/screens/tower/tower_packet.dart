// The packets of the pouch step (the user's pick A, 24 December 2026): a
// parchment packet folded round its cards like a letter, tied with a ribbon
// in the kind's colour under a wax seal stamped with its emblem (Art's
// drawings, assets/visuals/tower_packets/: each kind and each clan in three
// states, closed, cracked and open; the seal and emblem are Art's, never
// recoloured). Opening one cracks the seal, then the flap opens and the
// cards rise out of it; short, and a tap skips it (tower_pouch_step.dart).
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../data/tower/tower_pouch.dart';
import '../../data/tower/tower_run.dart' show TowerMode, TowerRun;

/// Whether the pouch step deals packets (the user's pick A) instead of the
/// tall card backs.
bool towerPacketsOn = true;

/// The closed packet in art pixels: a loot packet, a clan's taller one. The
/// open one is taller still (its cards stand out of it), bottom-aligned.
const Size towerPacketLootArt = Size(46, 88);
const Size towerPacketClanArt = Size(46, 102);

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

/// The picture of [pouch]'s packet in [state] (closed, cracked or open).
String towerPacketAssetOf(TowerPouch pouch,
        [String state = 'closed', bool better = false]) =>
    _asset(pouch, state, better);

String _asset(TowerPouch pouch, String state, [bool better = false]) {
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
      '_$state.png';
}

/// Loads [pouches]' packets in every state ahead of the opening, so it never
/// shows a blank packet.
void towerPacketPrecache(BuildContext context, Iterable<TowerPouch> pouches,
    {Set<TowerPouch> better = const {}}) {
  for (final p in pouches) {
    for (final state in const ['closed', 'cracked', 'open']) {
      precacheImage(AssetImage(_asset(p, state, better.contains(p))), context,
          onError: (_, __) {});
    }
  }
}

/// The closed packet's height for a width of [width], keeping its shape.
double towerPacketHeightFor(TowerPouch pouch, double width) {
  final art = pouch.kind == TowerPouchKind.clan
      ? towerPacketClanArt
      : towerPacketLootArt;
  return width * art.height / art.width;
}

/// One packet, [width] logical pixels wide, at [open] (0 sealed, 1 open):
/// the seal trembles and cracks in the first fifth, the flap opens by the
/// half, the cards rise to the end. Its box is the closed packet's; the open
/// one grows above it.
class TowerPacket extends StatelessWidget {
  const TowerPacket({
    super.key,
    required this.pouch,
    required this.width,
    this.open = 0,
    this.better = false,
  });

  final TowerPouch pouch;
  final double width;
  final double open;

  /// Wears the gold seal (towerPacketIsBetter).
  final bool better;

  @override
  Widget build(BuildContext context) {
    final height = towerPacketHeightFor(pouch, width);
    Widget image(String state) => Image.asset(_asset(pouch, state, better),
        width: width,
        fit: BoxFit.fitWidth,
        alignment: Alignment.bottomCenter,
        filterQuality: FilterQuality.none,
        gaplessPlayback: true,
        errorBuilder: (_, __, ___) => SizedBox(width: width, height: height));
    final Widget shown;
    if (open < 0.18) {
      // A small tremble before the seal gives.
      final shake = open <= 0 ? 0.0 : math.sin(open * 90) * 1.5;
      shown =
          Transform.translate(offset: Offset(shake, 0), child: image('closed'));
    } else if (open < 0.4) {
      shown = image('cracked');
    } else {
      // The open packet revealed from the foot up: the flap, then the cards
      // rising out of it.
      final rise =
          Curves.easeOutCubic.transform(((open - 0.4) / 0.6).clamp(0.0, 1.0));
      // The packet sinks as it grows, so its top stays where it was and
      // the flap never covers the tabs above the hand.
      // The open picture's height over the closed one's (Art: 146 / 88, a
      // clan's 160 / 102).
      final clan = pouch.kind == TowerPouchKind.clan;
      final tall = clan ? 160 / 102 : 146 / 88;
      final grow = height * (tall - 1) * rise;
      shown = Transform.translate(
        offset: Offset(0, grow),
        child: ClipRect(
          child: Align(
            alignment: Alignment.bottomCenter,
            heightFactor: 1 / tall + (1 - 1 / tall) * rise,
            child: image('open'),
          ),
        ),
      );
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
