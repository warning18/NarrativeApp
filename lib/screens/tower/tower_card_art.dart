// The picture on a Tower card (v2.3, UX-2): one lookup, so Art's own
// vignettes replace the stand-ins without touching a card. The key is
// "kind:variant" first, then "kind"; a card that finds neither keeps its
// kind's stand-in, a plate of the Tower's own ink. Art's keys:
//   skill:<element>  Fire, Earth, Wind, Water, Ice, Light, Electricity, Void, None
//                    (v2.10.409: all nine are the one open book)
//   upgrade          the book with an up-arrow, the rank-up card
//   die              one for every die
//   spell:<family>   Damage, Ward, Heal, Hex (a spell's `effect`)
//   oath             the clan banner on a plate (composed in code)
//
// To add Art's pictures: put the files in assets/visuals/tower_cards/, declare
// the folder in pubspec.yaml, and add an entry to [towerCardArt].
import '../../utils/pixel_icons/skill_icons.dart';

/// Art's vignettes: "kind:variant" or "kind" to an asset path (Art's set,
/// v2.3). The oath's is composed in code from the clan's banner.
const Map<String, String> towerCardArt = {
  'skill:Fire': '$_dir/skill_book.png',
  'skill:Earth': '$_dir/skill_book.png',
  'skill:Wind': '$_dir/skill_book.png',
  'skill:Water': '$_dir/skill_book.png',
  'skill:Ice': '$_dir/skill_book.png',
  'skill:Light': '$_dir/skill_book.png',
  'skill:Electricity': '$_dir/skill_book.png',
  'skill:Void': '$_dir/skill_book.png',
  'skill:None': '$_dir/skill_book.png',
  // A skill upgrade: the same book with a red up-arrow.
  'upgrade': '$_dir/skill_rank_up.png',
  'die': '$_dir/die.png',
  'rare': '$_dir/rare_rule.png',
  'rare:overflow': '$_dir/rare_overflow.png',
  'rare:spare_die': '$_dir/rare_spare_die.png',
  'rare:grudge': '$_dir/rare_grudge.png',
  'rare:hexborn': '$_dir/rare_hexborn.png',
  'fuse': '$_dir/fuse.png',
  'fall': '$_dir/fall.png',
  'spell:Damage': '$_dir/spell_damage.png',
  'spell:Ward': '$_dir/spell_ward.png',
  'spell:Heal': '$_dir/spell_heal.png',
  'spell:Hex': '$_dir/spell_hex.png',
  // The floor loot (rules 2): gear, a bundle of supplies, a purse.
  'gear': '$_dir/loot_equipment.png',
  'bundle': '$_dir/loot_item.png',
  'purse': '$_dir/loot_money.png',
};

/// Art's folder (assets/visuals/tower_cards/).
const String towerCardsDir = _dir;
const String _dir = 'assets/visuals/tower_cards';

/// The keyed emblems (the picture with its paper cut away) a card draws over
/// its ground (towerCardGrounds), by "kind" or "kind:variant"; a card whose
/// picture has no entry here keeps its full picture and no ground (Ward, Heal
/// and Hex spells, the rare and fuse pictures).
const Map<String, String> towerCardEmblems = {
  'skill': '$_dir/emblem_skill_book.png',
  'upgrade': '$_dir/emblem_skill_rank_up.png',
  'gear': '$_dir/emblem_loot_equipment.png',
  'bundle': '$_dir/emblem_loot_item.png',
  'purse': '$_dir/emblem_loot_money.png',
  'die': '$_dir/emblem_die.png',
  'spell:Damage': '$_dir/emblem_spell_damage.png',
};

/// The keyed emblem of a card of [kind] and [variant], or null.
String? towerCardEmblem(String kind, {String? variant}) =>
    towerCardEmblems['$kind:${variant ?? ''}'] ?? towerCardEmblems[kind];

/// Art's frame (a nine-slice, 112 x 160, an 11 px border), the blank wax seal
/// the rarity's pips are drawn over, and the "new" stamp (for the synergy slot,
/// unused until Core defines it).
const String towerCardFrame = '$_dir/frame_tarot.png';
const String towerCardSealBlank = '$_dir/seal_blank.png';
const String towerCardStamp = '$_dir/stamp_new.png';

/// What a card shows until Art's picture is there, by kind.
const Map<String, String> towerCardStandIn = {
  'skill': 'assets/visuals/tower/tower_ward5.png',
  'die': 'assets/visuals/tower/tower_shop.png',
  'spell': 'assets/visuals/tower/tower_parley.png',
  'oath': 'assets/visuals/tower/tower_bargain.png',
};

/// The vignette of a card of [kind] ('skill', 'die', 'spell' or 'oath') and,
/// when it has one, its [variant]: a skill's element, a spell's family.
String towerCardVignette(
  String kind, {
  String? variant,
  Map<String, String> art = towerCardArt,
}) {
  if (variant != null && variant.isNotEmpty) {
    final own = art['$kind:$variant'];
    if (own != null) return own;
  }
  return art[kind] ?? towerCardStandIn[kind] ?? towerCardStandIn['skill']!;
}

/// The cut-paper die of [faces] sides (Art's blank-faced 44 px picture; the
/// card or the panel draws the mark on it), or null for a shape with none: the
/// d4, d6, d8, d10, d12 and d20.
String? towerCutPaperDie(int faces) =>
    const {4, 6, 8, 10, 12, 20}.contains(faces)
        ? 'assets/visuals/dice/die_d${faces}_cutpaper_44.png'
        : null;

/// The small picture of a skill or a spell: its icon when it has one.
String? towerCardIcon(String kind, String id, {int? faces}) {
  switch (kind) {
    case 'die':
      return faces == null ? null : towerCutPaperDie(faces);
    default:
      return SkillIcons.allIds.contains(id) ? SkillIcons.pathFor(id) : null;
  }
}

/// A skill's rarity as a number: 0 common to 4 legendary; null for anything
/// that has none (dice and spells).
int? towerRarityIndex(String? rarity) {
  const order = ['common', 'uncommon', 'rare', 'epic', 'legendary'];
  final i = order.indexOf((rarity ?? '').toLowerCase());
  return i < 0 ? null : i;
}

/// A spell's family for the vignette: its `effect` in Art's words (Damage,
/// Ward, Heal, Hex).
String towerSpellFamily(String? effect) => switch (effect) {
      'Block' => 'Ward',
      'Status' => 'Hex',
      'Cleanse' => 'Heal',
      final e? when e.isNotEmpty => e,
      _ => 'Damage',
    };
