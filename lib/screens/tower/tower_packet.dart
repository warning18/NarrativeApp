// The packets of the pouch step (the user's pick A, 24 December 2026): a
// parchment packet folded round its cards like a letter, closed by a wax seal
// in the kind's colour stamped with its emblem (the emblem once, in the seal).
// Opening it breaks the seal, lifts the flap and the cards rise out of it;
// short, and a tap skips it (tower_pouch_step.dart).
//
// The pictures are stand-ins drawn by code until Art's drawings come, under
// the same names and sizes (assets/visuals/tower_packets/): the body in three
// states, 46 x 88 art pixels (a clan's 50 x 112), and a neutral seal of
// 22 x 22, whole and in two halves, tinted here.
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../data/tower/tower_pouch.dart';
import 'ink/ink_palette.dart';

/// Whether the pouch step deals packets (the user's pick A) instead of the
/// tall card backs.
bool towerPacketsOn = true;

/// The body's canvas in art pixels: a loot packet, a clan's taller one.
const Size towerPacketLootArt = Size(46, 88);
const Size towerPacketClanArt = Size(50, 112);

/// The seal's centre on the body, in art pixels from the top left (where the
/// flap's point rests), and its side.
const double _sealSide = 22;
Offset _sealAt(bool clan) => clan ? const Offset(25, 53) : const Offset(23, 43);

/// Loads every packet picture ahead of the opening.
void towerPacketPrecache(BuildContext context) {
  for (final kind in const ['loot', 'clan']) {
    for (final state in const ['closed', 'broken', 'open']) {
      precacheImage(
          AssetImage('assets/visuals/tower_packets/packet_${kind}_$state.png'),
          context,
          onError: (_, __) {});
    }
  }
  for (final name in const ['seal', 'seal_half_l', 'seal_half_r']) {
    precacheImage(AssetImage('assets/visuals/tower_packets/$name.png'), context,
        onError: (_, __) {});
  }
}

/// The packet's height for a width of [width], keeping its art's shape.
double towerPacketHeightFor(TowerPouch pouch, double width) {
  final art = pouch.kind == TowerPouchKind.clan
      ? towerPacketClanArt
      : towerPacketLootArt;
  return width * art.height / art.width;
}

/// The seal's colour: the kind's own (Apollo), a clan's its own.
Color towerPacketSealColor(TowerPouch pouch, Color clanColour) =>
    switch (pouch.kind) {
      TowerPouchKind.gear => const Color(0xFF4F8FBA),
      TowerPouchKind.supplies => const Color(0xFF75A743),
      TowerPouchKind.purse => const Color(0xFFDE9E41),
      TowerPouchKind.gamble => const Color(0xFFCF573C),
      TowerPouchKind.clan => clanColour,
    };

/// The emblem stamped in the seal.
Widget _emblem(TowerPouch pouch, double side) {
  Widget img(String asset, {Alignment align = Alignment.center}) =>
      Image.asset(asset,
          width: side,
          height: side,
          fit: BoxFit.contain,
          alignment: align,
          filterQuality: FilterQuality.none,
          errorBuilder: (_, __, ___) => const SizedBox.shrink());
  final Widget art = switch (pouch.kind) {
    TowerPouchKind.gear =>
      img('assets/visuals/tower_cards/emblem_loot_equipment.png'),
    TowerPouchKind.supplies =>
      img('assets/visuals/tower_cards/emblem_loot_item.png'),
    TowerPouchKind.purse =>
      img('assets/visuals/tower_cards/emblem_loot_money.png'),
    TowerPouchKind.gamble =>
      const FittedBox(child: Icon(Icons.question_mark, color: inkBlack)),
    TowerPouchKind.clan => img('assets/visuals/banners/clan_${pouch.id}.png',
        align: const Alignment(0, -0.2)),
  };
  // Pressed into the wax: one dark tone.
  return SizedBox.square(
      dimension: side,
      child: ColorFiltered(
          colorFilter:
              const ColorFilter.mode(Color(0xCC241527), BlendMode.srcIn),
          child: art));
}

/// One packet, [width] logical pixels wide, at [open] (0 sealed, 1 open: the
/// seal breaks in the first fifth, the flap lifts by the half, the cards rise
/// to the end).
class TowerPacket extends StatelessWidget {
  const TowerPacket({
    super.key,
    required this.pouch,
    required this.width,
    required this.sealColor,
    this.open = 0,
  });

  final TowerPouch pouch;
  final double width;
  final Color sealColor;
  final double open;

  @override
  Widget build(BuildContext context) {
    final clan = pouch.kind == TowerPouchKind.clan;
    final art = clan ? towerPacketClanArt : towerPacketLootArt;
    final px = width / art.width;
    final height = art.height * px;
    final kind = clan ? 'clan' : 'loot';
    final state = open < 0.2
        ? 'closed'
        : open < 0.45
            ? 'broken'
            : 'open';
    final seal = _sealAt(clan) * px;
    final side = _sealSide * px;
    final breakT = (open / 0.35).clamp(0.0, 1.0);
    final rise =
        Curves.easeOutCubic.transform(((open - 0.45) / 0.55).clamp(0.0, 1.0));
    Widget tinted(String asset) => ColorFiltered(
        colorFilter: ColorFilter.mode(sealColor, BlendMode.modulate),
        child: Image.asset(asset,
            width: side,
            height: side,
            fit: BoxFit.fill,
            filterQuality: FilterQuality.none,
            errorBuilder: (_, __, ___) => const SizedBox.shrink()));
    return SizedBox(
      width: width,
      height: height,
      child: Stack(clipBehavior: Clip.none, children: [
        // The cards rising out of the mouth, behind the body's front.
        if (rise > 0)
          for (final (i, dx) in const [(0, -0.22), (1, 0.0), (2, 0.22)])
            Positioned(
              left: width * (0.5 + dx) - width * 0.22,
              top: 14 * px - height * 0.55 * rise + (i == 1 ? -6 * px : 0),
              child: Transform.rotate(
                angle: dx * 0.6,
                child: Container(
                  width: width * 0.44,
                  height: width * 0.62,
                  decoration: BoxDecoration(
                      color: inkPaper,
                      border: Border.all(color: inkBlack, width: 1.2),
                      borderRadius: BorderRadius.circular(2)),
                  child: Container(
                    margin: EdgeInsets.all(width * 0.04),
                    decoration: BoxDecoration(
                        border: Border.all(color: sealColor, width: 1.2)),
                  ),
                ),
              ),
            ),
        Positioned.fill(
          child: Image.asset(
              'assets/visuals/tower_packets/packet_${kind}_$state.png',
              fit: BoxFit.fill,
              filterQuality: FilterQuality.none,
              errorBuilder: (_, __, ___) => const ColoredBox(color: inkSand)),
        ),
        // The seal: whole, then its two halves falling apart.
        if (open < 0.2)
          Positioned(
            left: seal.dx - side / 2,
            top: seal.dy - side / 2,
            child: Stack(alignment: Alignment.center, children: [
              tinted('assets/visuals/tower_packets/seal.png'),
              _emblem(pouch, side * 0.46),
            ]),
          )
        else if (breakT < 1)
          for (final (half, dir) in const [('l', -1.0), ('r', 1.0)])
            Positioned(
              left: seal.dx - side / 2 + dir * side * 0.6 * breakT,
              top: seal.dy - side / 2 + height * 0.25 * breakT * breakT,
              child: Opacity(
                opacity: (1 - breakT).clamp(0.0, 1.0),
                child: Transform.rotate(
                  angle: dir * math.pi * 0.25 * breakT,
                  child: tinted(
                      'assets/visuals/tower_packets/seal_half_$half.png'),
                ),
              ),
            ),
      ]),
    );
  }
}
