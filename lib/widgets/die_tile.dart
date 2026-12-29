// A die as a still tile (v1.952): a real solid at rest (the cube for a d6)
// with the die's own mark (the flame, the wave, the crown: die_art.dart) on
// its front facet, in its own skin. Every die the player sees is a 3D object,
// rolling or not; the flat polygon is gone from the tiles too (the Tower's
// "Your dice", the loadout's list, the inventory's rows).
//
// Under about 24 px a facet has no room for a mark (a plain solid then, the
// skin still tells the die).
import 'package:flutter/material.dart';

import '../theme/palette.dart';

import 'die_3d.dart';
import 'die_art.dart';
import 'die_skins.dart';

class DieTile extends StatelessWidget {
  const DieTile({
    super.key,
    required this.dieId,
    required this.faces,
    this.size = 48,
    this.glowing = true,
    this.cutPaper = false,
  });

  /// The die's id (dice.json key), for its skin and its mark.
  final String? dieId;

  /// How many faces it has (its shape).
  final int faces;

  /// The square it is given: the solid fits in it.
  final double size;

  /// Whether the skin's glow shows (a die in play), or not.
  final bool glowing;

  /// Drawn as Art's cut-paper die with the die's mark on it (the Tower's one
  /// dice style, v2.10.51), when the shape has one (d4, d6, d8, d10, d12,
  /// d20); the solid otherwise.
  final bool cutPaper;

  @override
  Widget build(BuildContext context) {
    final shape = dieShapeOf(faces);
    final skin = dieSkinOf(dieId);
    final tone = glowing || skin.glow == null
        ? skin
        : DieSkin(
            skin.material,
            skin.base,
            skin.edge,
            skin.pattern,
            null,
            skin.plate,
          );
    if (cutPaper && const {4, 6, 8, 10, 12, 20}.contains(faces)) {
      return _cutPaperTile(shape, skin);
    }
    // The solids are drawn bigger than their square: fit them in this one.
    final fit = size / dieSolidScale(shape);
    final front = DieCubeFace(
      glyph: SizedBox(
        width: 48,
        height: 48,
        child: CustomPaint(painter: _MarkPainter(dieId, tone, shape)),
      ),
      color: skin.edge,
    );
    final blank = DieCubeFace(glyph: const SizedBox.shrink(), color: skin.edge);
    final sides = [front, for (var i = 1; i < 6; i++) blank];
    return SizedBox(
      key: Key('die_tile_${dieId ?? 'plain'}'),
      width: size,
      height: size,
      child: Center(
        child: Die3D(
          faces: sides,
          facets: shape == DieShape.d6
              ? null
              : [front, for (var i = 1; i < faces; i++) blank],
          accent: skin.edge,
          size: fit,
          shape: shape,
          skin: tone,
          still: true,
          artId: dieId,
        ),
      ),
    );
  }
}

const DieSkin _paperInk = DieSkin(
  'Cut paper',
  Palette.paperInk,
  Palette.paperInk,
  DiePattern.none,
);

extension on DieTile {
  /// Art's blank cut-paper die with the die's own mark drawn on it, and the
  /// skin's glow behind it when the die is in play.
  Widget _cutPaperTile(DieShape shape, DieSkin skin) => SizedBox(
        key: Key('die_tile_${dieId ?? 'plain'}'),
        width: size,
        height: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (glowing && skin.glow != null)
              DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(size * 0.22),
                  boxShadow: [
                    BoxShadow(
                      color: skin.glow!.withValues(alpha: 0.7),
                      blurRadius: size * 0.16,
                    ),
                  ],
                ),
              ),
            Image.asset(
              'assets/visuals/dice/die_d${faces}_cutpaper_44.png',
              width: size,
              height: size,
              fit: BoxFit.contain,
              filterQuality: FilterQuality.none,
              isAntiAlias: false,
              gaplessPlayback: true,
            ),
            SizedBox(
              width: size * 0.62,
              height: size * 0.62,
              child:
                  CustomPaint(painter: _MarkPainter(dieId, _paperInk, shape)),
            ),
          ],
        ),
      );
}

/// The die's art over a facet: [paintDieArt] in the box, with a ring of
/// corners for the marks that spike (a facet has no corners of the whole
/// die).
class _MarkPainter extends CustomPainter {
  const _MarkPainter(this.dieId, this.skin, this.shape);

  final String? dieId;
  final DieSkin skin;
  final DieShape shape;

  @override
  void paint(Canvas canvas, Size size) {
    final sides = switch (shape) {
      DieShape.d4 || DieShape.d8 => 3,
      DieShape.d12 => 5,
      _ => 4,
    };
    final corners = [
      for (var i = 0; i < sides; i++)
        Offset.fromDirection(-1.5708 + i * 6.2832 / sides, 0.9),
    ];
    paintDieArt(canvas, size, dieId, skin, corners);
  }

  @override
  bool shouldRepaint(_MarkPainter old) =>
      old.dieId != dieId || old.skin != skin || old.shape != shape;
}
