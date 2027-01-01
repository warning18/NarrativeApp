// A character's head, wherever a card needs a face (the fight's slots, the
// "Qui combat ?" card, the scene vignette, a spell's target list, an NPC's
// page): a crop of its sprite (assets/visuals/heads, made by
// tool/gen_fight_heads.py), found for the hero, Vica, every enemy (the ones
// that borrow another's icon wear that icon's head) and every NPC that is
// one; or, when there is none, its initial on a disc. One place to say which
// head a name gets, so a card never shows a letter where art exists.
import 'package:flutter/material.dart';

import 'dart:ui' as ui;

import '../utils/pixel_icons/enemy_icons.dart';
import '../screens/tower/tower_look.dart' show TowerPanelStyle;
import 'fight_sprites.dart';
import 'hero_sprite.dart';
import 'native_figure.dart';

/// The characters whose head is Art's one-canvas crop (v2.10.51): the top of
/// the full figure's west frame on a 32 x 24 canvas, in native pixels, so every
/// head fills a slot at one scale. Drawn from the file (not measured off the
/// sprite), borrowed icons or not.
const Set<String> _canvasHeads = {
  'aurel_vane',
  'bone_warden',
  'catacomb_ghoul',
  'claimant_morrow',
  'claimant_vane',
  'cultist_acolyte',
  'dock_overseer',
  'frost_kept_giant',
  'glass_shepherd',
  'hollow_court_inquisitor',
  'hollow_court_zealot',
  'hollow_reflection',
  'horn_taker',
  'inquisition_high_warden',
  'inquisition_legate',
  'inquisition_penitent',
  'inquisition_warden',
  'iron_golem',
  'tower_banner_shroud',
  'tower_lantern_giant',
  'knell_keeper',
  'kroll_the_branded',
  'plague_hound',
  'purifier_vell',
  'rat_matriarch',
  'smuggler_captain',
  'strand_colossus',
  'street_bandit',
  'tear_spawn',
  'void_manifestation',
  'void_sovereign',
  'void_stalker',
  'void_wisp',
  'white_admiral',
  'white_soldier',
  'wreck_scavenger',
};

/// Heads of figures that have a sprite of their own though their enemy
/// record borrows another icon (the borrowed one would be the wrong face).
const Set<String> _ownHeads = {..._canvasHeads, ..._npcHeads};

/// The story's people who have a head cut from their own figure
/// (tool/gen_fight_heads.py, art/npc-heads).
const Set<String> _npcHeads = {
  'keeper_weaponsmith_forge',
  'keeper_arcane_bazaar',
  'keeper_apothecary_row',
  'keeper_arcane_academy',
  'keeper_ossuary_relics',
  'keeper_last_lantern',
  'keeper_anchorage_chandlery',
  'keeper_black_market_docks',
  'old_harker',
  'sign_painter',
  'joss_harrow',
  'wick_sweeper',
  'dorran_quill',
};

/// Foes that have their own icon but no head yet: the head of the one they
/// stood in for (Brine Jack's icon is Art's since v2.10.54).
const Map<String, String> _headBorrowed = {
  'brine_jack': 'smuggler_captain',
  // The Green Descent's seven drawn foes (Art's icons since v2.10.244) keep
  // the head of the Tower foe they stood in for, until a head is cut for each.
  'descent_howler_pack': 'harbor_rat',
  'descent_jaguar': 'plague_hound',
  'descent_strangler_fig': 'kraken_arm',
  'descent_moss_warden': 'iron_golem',
  'descent_stone_sentinel': 'strand_colossus',
  'descent_waking_finger': 'frost_kept_giant',
  'descent_gardener': 'horn_taker',
};

/// The head image of character [id] (hero, a companion, an enemy, an NPC),
/// or null when none can exist (the asset may still be missing: the widget
/// falls back to the letter then).
String headAssetOf(String id) {
  if (id.isEmpty) return '';
  final name = _ownHeads.contains(id)
      ? id
      : _headBorrowed[id] ??
          EnemyIcons.pathFor(id).split('/').last.replaceAll('.png', '');
  return 'assets/visuals/heads/$name.png';
}

class HeadAvatar extends StatelessWidget {
  const HeadAvatar({
    super.key,
    required this.id,
    required this.name,
    this.size = 36,
    this.accent,
    this.dim = false,
    this.fallback,
  });

  /// The character's id (see [headAssetOf]).
  final String id;

  /// The name, for the initial when there is no head.
  final String name;
  final double size;

  /// The disc's colour behind the initial (the primary colour by default).
  final Color? accent;
  final bool dim;

  /// Shown instead of the initial when there is no head (an NPC's kind
  /// icon, a voice).
  final Widget? fallback;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final initial = name.isEmpty ? '?' : name[0].toUpperCase();
    final letter = Center(
      child: fallback ??
          Container(
            width: size * 0.74,
            height: size * 0.74,
            alignment: Alignment.center,
            decoration: BoxDecoration(
                shape: BoxShape.circle, color: accent ?? scheme.primary),
            child: Text(initial,
                style: TextStyle(
                    color: Colors.white,
                    fontSize: size * 0.4,
                    fontWeight: FontWeight.bold)),
          ),
    );
    final asset = headAssetOf(id);
    // The Tower's ink: the portrait in the ink greys, a square frame.
    final inked = TowerPanelStyle.of(context);
    return Opacity(
      opacity: dim ? 0.45 : 1,
      child: Container(
        key: Key('head_$id'),
        width: size,
        height: size,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHighest.withValues(alpha: 0.7),
          borderRadius: BorderRadius.circular(inked ? 0 : 8),
        ),
        child: inked
            ? ColorFiltered(
                colorFilter: _inkPortrait,
                child: _spriteHead(context, asset, letter))
            : _spriteHead(context, asset, letter),
      ),
    );
  }

  /// The head cropped from the character's standing sprite when there is one
  /// (the new art), else the old head picture, else the letter.
  Widget _spriteHead(BuildContext context, String asset, Widget letter) {
    // A Tower hero drawn from its native figure (native_figure.dart): its
    // own head, never the old people's.
    if (id == 'hero') {
      if (NativeHeroScope.of(context) case final native?) {
        return NativeHeroHead(figure: native, fallback: letter);
      }
    }
    final set = id == 'hero'
        ? heroSpriteOf(context)
        : enemyFightSprite(id) ?? companionFightSprite(id);
    final old = asset.isEmpty
        ? letter
        : Image.asset(
            asset,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.none,
            isAntiAlias: false,
            errorBuilder: (_, __, ___) => letter,
          );
    if (set == null || _canvasHeads.contains(id)) return old;
    return ValueListenableBuilder<int>(
      valueListenable: FightSpriteImages.loaded,
      builder: (context, _, __) {
        final image = FightSpriteImages.idleOf(set);
        final head = FightSpriteImages.headOf(set);
        if (image == null || head == null) return old;
        return CustomPaint(
          key: Key('head_sprite_$id'),
          painter: _HeadPainter(image, head),
        );
      },
    );
  }
}

class _HeadPainter extends CustomPainter {
  _HeadPainter(this.image, this.rect);

  final ui.Image image;
  final ui.Rect rect;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawImageRect(
      image,
      rect,
      Offset.zero & size,
      Paint()
        ..filterQuality = FilterQuality.none
        ..isAntiAlias = false);

  @override
  bool shouldRepaint(_HeadPainter old) =>
      old.image != image || old.rect != rect;
}

/// A portrait in the ink greys.
const ColorFilter _inkPortrait = ColorFilter.matrix(<double>[
  0.40, 0.40, 0.40, 0, 0, //
  0.40, 0.40, 0.40, 0, 4,
  0.42, 0.42, 0.42, 0, 8,
  0, 0, 0, 1, 0,
]);
