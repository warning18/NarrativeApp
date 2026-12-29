// A one-colour pixel glyph (v1.907): the game's own little marks (lock, star,
// the empty-slot silhouettes, block) as 16 x 16 masks that the theme tints,
// so light, dark and faded states cost nothing. Each is a PNG under
// assets/icons/glyphs/; until Art's file for a glyph is in the bundle the
// glyph shows its Material stand-in, same size and colour, so a screen never
// shows a hole. Drawn nearest neighbour, on the size scale (IconSize).
import 'package:flutter/material.dart';

import '../theme/icon_sizes.dart';

enum PixelGlyphs {
  lock('lock', Icons.lock),

  /// The 8 x 8 lock with its ink ring, for badges (drawn at 16 dp, 2x).
  lock8('lock8', Icons.lock, tinted: false),
  star('star', Icons.star, tinted: false),
  block('block', Icons.block, tinted: false),
  slotHead('slot_head', Icons.sports_motorsports_outlined),
  slotBody('slot_body', Icons.checkroom_outlined),
  slotWeapon('slot_weapon', Icons.gavel),
  slotLegs('slot_legs', Icons.airline_seat_legroom_normal),
  slotFeet('slot_feet', Icons.hiking),
  slotBanner('slot_banner', Icons.flag_outlined),
  slotBag('slot_bag', Icons.inventory_2_outlined),

  // The Tower's own glyphs (v2.10.54, Art's tower-set board): pictures with
  // their own colours, 24 px drawn 1x (IconSize.s24); the boon also at 32.
  towerSetback('tower_setback24', Icons.trending_down, tinted: false),
  towerShortcut('tower_shortcut24', Icons.stairs, tinted: false),
  towerRival('tower_rival24', Icons.bolt, tinted: false),
  towerMerchant('tower_merchant24', Icons.storefront_outlined, tinted: false),
  towerBargain('tower_bargain24', Icons.balance, tinted: false),
  towerBoon('tower_boon24', Icons.auto_awesome_outlined, tinted: false),
  towerBoon32('tower_boon32', Icons.auto_awesome_outlined, tinted: false),
  towerHeat('tower_heat24', Icons.local_fire_department, tinted: false),
  towerParley('tower_parley24', Icons.forum_outlined, tinted: false),
  towerTimer('tower_timer24', Icons.timer_outlined, tinted: false),
  towerHistory('tower_history24', Icons.history, tinted: false),
  towerLeave('tower_leave24', Icons.logout, tinted: false),
  towerWarning('tower_warning24', Icons.warning_amber, tinted: false),
  towerDiceFallback('tower_dice_fallback24', Icons.casino, tinted: false),

  // The Hooded Stranger's wares (v2.10.273): 32 px pictures with their own
  // colours, Art's files (9 December).
  towerWareRare32('tower_ware_rare32', Icons.style_outlined, tinted: false),
  towerWareSealed32(
    'tower_ware_sealed32',
    Icons.inventory_2_outlined,
    tinted: false,
  ),
  towerWareCharm32('tower_ware_charm32', Icons.cloud_queue, tinted: false),
  towerWareMap32('tower_ware_map32', Icons.map_outlined, tinted: false),
  towerWareBlood32(
    'tower_ware_blood32',
    Icons.water_drop_outlined,
    tinted: false,
  ),

  // The rare merchants' wares with no picture of their own in the game
  // (v2.10.408): Art's 32 px files, the same family.
  towerWareSkillFuse32(
    'tower_ware_skill_fuse32',
    Icons.merge_type,
    tinted: false,
  ),
  towerWareSkillRank32(
    'tower_ware_skill_rank32',
    Icons.keyboard_double_arrow_up,
    tinted: false,
  ),
  towerWareSkillFresh32(
    'tower_ware_skill_fresh32',
    Icons.edit_off,
    tinted: false,
  ),
  towerWareDiceCut32(
    'tower_ware_dice_cut32',
    Icons.casino_outlined,
    tinted: false,
  ),
  towerWareRelicLight32(
    'tower_ware_relic_light32',
    Icons.local_fire_department,
    tinted: false,
  );

  const PixelGlyphs(this.file, this.fallback, {this.tinted = true});

  /// Whether the file is a white mask the theme tints (the lock, the slot
  /// silhouettes) or a picture with its own colours (the star, the block).
  final bool tinted;

  /// The file name under assets/icons/glyphs/ (without .png).
  final String file;

  /// What shows until the file is in the bundle.
  final IconData fallback;

  String get asset => 'assets/icons/glyphs/$file.png';
}

class PixelGlyph extends StatelessWidget {
  const PixelGlyph(
    this.glyph, {
    super.key,
    this.size = IconSize.s16,
    this.color,
    this.opacity = 1,
  });

  final PixelGlyphs glyph;

  /// A size of the scale (see [IconSize]).
  final double size;

  /// The tint; the ambient icon colour when null.
  final Color? color;

  /// 1 normally; less for a faded (locked or empty) state.
  final double opacity;

  @override
  Widget build(BuildContext context) {
    final tint = color ?? IconTheme.of(context).color ?? Colors.black;
    final fallback = Icon(glyph.fallback, size: size, color: tint);
    Widget child = Image.asset(
      glyph.asset,
      width: size,
      height: size,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.none,
      isAntiAlias: false,
      // A mask is white (its ink pixels stay dark): multiplied by the tint.
      color: glyph.tinted ? tint : null,
      colorBlendMode: glyph.tinted ? BlendMode.modulate : null,
      errorBuilder: (context, error, stack) => fallback,
    );
    if (opacity < 1) child = Opacity(opacity: opacity, child: child);
    return Semantics(excludeSemantics: true, child: child);
  }
}
