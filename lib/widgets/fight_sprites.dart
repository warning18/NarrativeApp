// The sprites that stand in a fight (the hero today, the enemies that have
// art after it): which art a character gets, and how it is loaded. Adding
// one is a data change here, never a change to the fight's layout: a
// FightSpriteSet says where its images are and how big a frame is, and the
// fight sizes and places the figure from that.
//
// Every hero is the ronin (assets/visuals/walker) today; the user's later art
// plugs in here, by profession, race or both. A set whose image is missing
// falls back to the ronin rather than failing.
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// One figure's art: a standing frame, an optional walk strip, the size of a
/// frame in image pixels, and which way it faces.
@immutable
class FightSpriteSet {
  const FightSpriteSet({
    required this.id,
    required this.idleAsset,
    required this.frameWidth,
    required this.frameHeight,
    this.walkAsset,
    this.frames = 1,
    this.facesEast = true,
    this.footInset = 0,
    this.drawScale = 1,
  });

  /// A name for the set (a cache key, and what tests say).
  final String id;

  /// The standing frame: an image of [frameWidth] x [frameHeight] pixels, or
  /// a strip of them (the first frame is the standing one).
  final String idleAsset;

  /// The walk strip, [frames] frames wide; null for a figure with none.
  final String? walkAsset;
  final int frameWidth;
  final int frameHeight;
  final int frames;

  /// How the art is drawn: true for the hero (east, toward the enemies on
  /// the right); false for an enemy drawn facing west, toward the hero. It
  /// says which way the figure lunges.
  final bool facesEast;

  /// The empty rows under the feet in the image, in image pixels.
  final int footInset;

  /// How big the figure stands next to the others: 1 for the usual 48 pixel
  /// figure, less for a creature drawn on a bigger canvas than its size in the
  /// world (a rat is not taller than the ronin).
  final double drawScale;

  @override
  bool operator ==(Object other) => other is FightSpriteSet && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

/// The ronin of the side view (assets/visuals/walker): the placeholder hero,
/// and what every missing set falls back to.
const FightSpriteSet roninSprite = FightSpriteSet(
  id: 'ronin',
  idleAsset: 'assets/visuals/walker/ronin_idle_east.png',
  walkAsset: 'assets/visuals/walker/ronin_walk_east.png',
  frameWidth: 42,
  frameHeight: 47,
  frames: 8,
);

/// The hero's figures, by people and calling (the user's PixelLab Hero
/// states, 48 x 48, facing east, the figure 44 tall with four empty rows under
/// the feet). A dwarf or an orc wears their people's figure; every other
/// people wears the calling's (an elf or a voidkin has no figure of their
/// own yet, so they wear the human's). A hero whose raceId and professionId
/// match nothing keeps the ronin.
const Map<String, String> _heroByRace = {
  'dwarf': 'dwarf',
  'orc': 'orc',
};

const Map<String, String> _heroByCalling = {
  'warrior': 'warrior',
  'mage': 'mage',
  'rogue': 'rogue',
  'cleric': 'cleric',
  'ranger': 'ranger',
};

/// Whose walk the side view paints for a hero of [raceId] and
/// [professionId]: the figure's own name (every figure has a walk), 'ronin'
/// for a hero who has none (not made yet, or an unknown calling).
String heroWalkName(String raceId, String professionId) =>
    _heroByRace[raceId] ?? _heroByCalling[professionId] ?? 'ronin';

/// The figure of a hero of [raceId] and [professionId] (the ids of
/// races.json and professions.json; '' before the character is made).
FightSpriteSet heroSpriteFor(String raceId, String professionId) {
  final name = _heroByRace[raceId] ?? _heroByCalling[professionId];
  if (name == null) return roninSprite;
  return FightSpriteSet(
    id: 'hero_$name',
    idleAsset: 'assets/visuals/heroes/${name}_idle_east.png',
    frameWidth: 48,
    frameHeight: 48,
    footInset: 4,
  );
}

const String _fighters = 'assets/visuals/fighters';

/// The frame size and the empty rows under the feet of the sprites that are
/// not the usual 48 x 48 low top-down figure: the sewer's vermin are 60 x 60
/// side views (art/pixellab/sewer).
const Map<String, ({int size, int foot, double scale})> _enemyFrames = {
  'rat': (size: 60, foot: 1, scale: 0.7),
  'rat_matriarch': (size: 60, foot: 4, scale: 0.85),
  'plague_hound': (size: 60, foot: 2, scale: 0.85),
  // Tier A (Art's hand-off): the hound on the plague hound's frame.
  'void_hound': (size: 60, foot: 2, scale: 0.85),
  'iron_golem': (size: 60, foot: 3, scale: 0.9),
  'void_sovereign': (size: 60, foot: 2, scale: 0.9),
  // The Tower's figures drawn on a 60 px canvas (Art's hand-off): a person
  // fills it, so it is drawn smaller than the 48 px figures' own scale.
  'white_admiral': (size: 60, foot: 0, scale: 0.85),
  'tear_spawn': (size: 60, foot: 1, scale: 0.85),
  'cultist_acolyte': (size: 60, foot: 1, scale: 0.8),
  'claimant_morrow': (size: 60, foot: 1, scale: 0.85),
  'hunter': (size: 64, foot: 7, scale: 0.92),
  'knight_cape': (size: 64, foot: 7, scale: 0.92),
  'pole_arm': (size: 64, foot: 7, scale: 0.92),
  'axe_soldier': (size: 64, foot: 7, scale: 0.92),
  'watchman': (size: 64, foot: 7, scale: 0.92),
  'hooded_merc': (size: 64, foot: 7, scale: 0.92),
  'spear_merc': (size: 64, foot: 7, scale: 0.92),
};

FightSpriteSet _enemySet(String name) {
  final frame = _enemyFrames[name];
  return FightSpriteSet(
    id: name,
    idleAsset: '$_fighters/${name}_idle_west.png',
    frameWidth: frame?.size ?? 48,
    frameHeight: frame?.size ?? 48,
    facesEast: false,
    footInset: frame?.foot ?? 2,
    drawScale: frame?.scale ?? 1,
  );
}

/// Which sprite an enemy wears: enemy id to sprite name (the files of
/// assets/visuals/fighters). Adding an enemy's art is a line here and a file
/// there; an enemy with no line keeps its portrait card alone.
const Map<String, String> _enemySprites = {
  'aurel_vane': 'aurel_vane',
  'inquisition_warden': 'inquisition_warden',
  'white_soldier': 'white_soldier',
  'inquisition_soldier': 'inquisition_soldier_02',
  'inquisition_auxiliary': 'inquisition_soldier_03',
  'harbor_rat': 'rat',
  'rat_matriarch': 'rat_matriarch',
  'plague_hound': 'plague_hound',
  'wreck_scavenger': 'wreck_scavenger',
  'den_bouncer': 'den_bouncer',
  'den_looter': 'den_looter',
  'mire_returned_sedge': 'sedge_returned',
  'demon_imp': 'low_demon',
  'angel_sentinel': 'low_angel',
  'street_bandit': 'street_bandit',
  'iron_golem': 'iron_golem',
  'void_sovereign': 'void_sovereign',
  'claimant_morrow': 'claimant_morrow',
  'inquisition_high_warden': 'pole_arm',
  'dock_overseer': 'dock_overseer',
  'inquisition_legate': 'inquisition_legate',
  'purifier_vell': 'purifier_vell',
  'champion_mire': 'hooded_merc',
  'hollow_court_zealot': 'hollow_court_zealot',
  'brine_jack': 'spear_merc',
  'champion_compact': 'axe_soldier',
  'compact_quarryman_brodin': 'axe_soldier',
  'slum_thug': 'axe_soldier',
  'compact_anvil_deaf_tove': 'hunter',
  // The Tower's wardens, bosses and the rest, each with its own figure
  // (Art's hand-off, v2.10.51).
  'smuggler_captain': 'smuggler_captain',
  'kroll_the_branded': 'kroll_the_branded',
  'hollow_court_inquisitor': 'hollow_court_inquisitor',
  'knell_keeper': 'knell_keeper',
  'horn_taker': 'horn_taker',
  'strand_colossus': 'strand_colossus',
  'glass_shepherd': 'glass_shepherd',
  'white_admiral': 'white_admiral',
  'tear_spawn': 'tear_spawn',
  'void_manifestation': 'void_manifestation',
  'inquisition_penitent': 'inquisition_penitent',
  'cultist_acolyte': 'cultist_acolyte',
  'void_wisp': 'void_wisp',
  // The Tower's tier A foes (Art's hand-off, v2.10.340).
  'catacomb_ghoul': 'catacomb_ghoul',
  'bone_sexton': 'bone_sexton',
  'drowned_pilgrim': 'drowned_pilgrim',
  'hollow_reflection': 'hollow_reflection',
  'void_hound': 'void_hound',
};

/// The Green Descent's foes (Art's hand-off for QA #1728, 2.10.438): one
/// still each, facing the viewer (the jaguar and the caiman face left, toward
/// the hero), its canvas size and the row of its feet. The four guardians move
/// in the boss scene (fight_boss_anim.dart); the Gardener has its own figure.
const Map<String, ({int size, int feet})> _descentStills = {
  'descent_howler_pack': (size: 48, feet: 41),
  'descent_leafcutters': (size: 48, feet: 43),
  'descent_jaguar': (size: 48, feet: 41),
  'descent_thorn_liana': (size: 48, feet: 45),
  'descent_caiman': (size: 48, feet: 42),
  'descent_strangler_fig': (size: 48, feet: 44),
  'descent_crow_expedition': (size: 48, feet: 45),
  'descent_relic_hunters': (size: 48, feet: 45),
  'descent_lantern_husk': (size: 48, feet: 45),
  'descent_moss_warden': (size: 48, feet: 45),
  'descent_stone_sentinel': (size: 48, feet: 44),
  'descent_bone_keeper': (size: 48, feet: 46),
  'descent_waking_finger': (size: 60, feet: 55),
};

/// The Tower's foes that face the viewer (Art's south views, P3b, 2.10.458): canvas size, the row under the feet's last pixel, and how big
/// each stands next to the 48 px people. Only the Tower's scene draws them;
/// a story fight keeps the side figures.
const Map<String, ({int size, int bottom, double scale})> _towerSouth = {
  'angel_sentinel': (size: 48, bottom: 45, scale: 1),
  'cultist_acolyte': (size: 60, bottom: 59, scale: 0.8),
  'demon_imp': (size: 48, bottom: 45, scale: 1),
  'harbor_rat': (size: 60, bottom: 59, scale: 0.85),
  'inquisition_auxiliary': (size: 48, bottom: 45, scale: 1),
  'inquisition_soldier': (size: 48, bottom: 45, scale: 1),
  'inquisition_warden': (size: 48, bottom: 45, scale: 1),
  'street_bandit': (size: 48, bottom: 45, scale: 1),
  'void_wisp': (size: 48, bottom: 45, scale: 1),
  'white_soldier': (size: 48, bottom: 45, scale: 1),
  'wreck_scavenger': (size: 48, bottom: 46, scale: 1),
  // The six redrawn foes (Art's hand-off, approved by the user).
  'bone_sexton': (size: 48, bottom: 46, scale: 1),
  'catacomb_ghoul': (size: 48, bottom: 47, scale: 1),
  'drowned_pilgrim': (size: 48, bottom: 46, scale: 1),
  'hollow_reflection': (size: 48, bottom: 46, scale: 1),
  // A 64 px canvas for the long sword: the body (44 px) stands on row 56;
  // drawn at 48/64 of the canvas, a bit bigger than the others (about 1.15).
  'unmade_knight': (size: 64, bottom: 57, scale: 0.86),
  'void_hound': (size: 60, bottom: 58, scale: 0.85),
};

/// The south view of a Tower foe, or null: it has none yet (the side figure
/// stands in).
FightSpriteSet? towerSouthFoe(String enemyId) {
  final s = _towerSouth[enemyId];
  if (s == null) return null;
  return FightSpriteSet(
    id: 'south_$enemyId',
    idleAsset: 'assets/visuals/tower_south/${enemyId}_south.png',
    frameWidth: s.size,
    frameHeight: s.size,
    facesEast: false,
    footInset: s.size - s.bottom,
    drawScale: s.scale,
  );
}

/// The party's figures seen from behind (Art's north views, 48 px): the hero
/// by people and calling (assets/visuals/hero_north), a companion or a clan
/// fighter by id (assets/visuals/fighters_north). Null: none yet.
const Set<String> _northFighters = {
  'kelda', 'sable', 'grosh', 'liora', //
  'ashen_penitent', 'cinder_blade', 'lantern_warden', 'mire_courtier',
  'salt_crow', 'vigil_watcher',
};

FightSpriteSet? towerNorthHero(String raceId, String professionId) {
  final name = _heroByRace[raceId] ?? _heroByCalling[professionId];
  if (name == null) return null;
  return FightSpriteSet(
    id: 'north_hero_$name',
    idleAsset: 'assets/visuals/hero_north/$name.png',
    frameWidth: 48,
    frameHeight: 48,
    footInset: 0,
  );
}

/// The clan fighters' idle from behind (Art, version with the breath): a strip
/// of 8 frames of 48 px, played ping-pong at 6 fps. The breath is in the
/// frames, so no FoeBreath is ever added to these figures.
const Set<String> _northIdleFighters = {
  'ashen_penitent',
  'cinder_blade',
  'lantern_warden',
  'mire_courtier',
  'salt_crow',
  'vigil_watcher',
};

/// The strip of [id]'s idle from behind, or null: it has none (a still).
String? towerNorthIdleStrip(String id) => _northIdleFighters.contains(id)
    ? 'assets/visuals/fighters_north/${id}_idle_north_8f.png'
    : null;

FightSpriteSet? towerNorthFighter(String id) => _northFighters.contains(id)
    ? FightSpriteSet(
        id: 'north_$id',
        idleAsset: 'assets/visuals/fighters_north/${id}_north.png',
        frameWidth: 48,
        frameHeight: 48,
      )
    : null;

/// The art an enemy stands in the fight with (facing west, toward the
/// hero), or null: it has none yet, and the fight shows only its card.
FightSpriteSet? enemyFightSprite(String enemyId) {
  if (_descentStills[enemyId] case final still?) {
    return FightSpriteSet(
      id: enemyId,
      idleAsset: 'assets/visuals/descent/foes/${enemyId}_south.png',
      frameWidth: still.size,
      frameHeight: still.size,
      facesEast: false,
      footInset: still.size - 1 - still.feet,
    );
  }
  final name = _enemySprites[enemyId];
  return name == null ? null : _enemySet(name);
}

/// The companions that stand as figures (the Party tab, v1.898): companion id
/// to sprite name, the files of assets/visuals/fighters (art facing west, as
/// the enemies'; the party draws it mirrored, facing east with the hero).
const Map<String, String> _companionSprites = {
  'kelda': 'kelda',
  'sable': 'sable',
};

/// The figure a companion stands as, or null: they keep their portrait.
FightSpriteSet? companionFightSprite(String companionId) {
  final name = _companionSprites[companionId];
  return name == null ? null : _enemySet(name);
}

/// Which enemy a road event puts on the road when the event's own data does
/// not say (land_events.json names an enemy only in a fight choice): event id
/// to enemy id. UX's table, so the event data stays Core's and Narrative's.
const Map<String, String> _roadEventEnemies = {
  'inquisition_patrol': 'inquisition_soldier',
};

/// What stands on the road in front of the party at a land-crossing event:
/// the art of the enemy it is (the fight choice's [fightEnemyId], else the
/// table above), with [sprite] null for a placeholder figure when that enemy
/// has no art yet. Null when the event has no figure at all (a storm, a dry
/// well, the water seller: nothing in the data says who they are).
({FightSpriteSet? sprite})? roadEncounterFigure(String eventId,
    {String? fightEnemyId}) {
  final enemy = fightEnemyId ?? _roadEventEnemies[eventId];
  if (enemy == null) return null;
  return (sprite: enemyFightSprite(enemy));
}

/// The images of the sets, loaded once on first use.
abstract final class FightSpriteImages {
  static final Map<String, ui.Image> _idle = {};
  static final Map<String, Future<void>> _loading = {};
  static final Set<String> _missing = {};

  /// Counts the images in, for a widget to rebuild on.
  static final ValueNotifier<int> loaded = ValueNotifier(0);

  /// The set that will actually be drawn: [set], or the ronin once [set]'s
  /// image proved missing.
  static FightSpriteSet effective(FightSpriteSet set) =>
      _missing.contains(set.id) ? roninSprite : set;

  /// Whether [set]'s image proved missing: an enemy that is so shows no
  /// figure (only the hero falls back to the ronin).
  static bool failed(FightSpriteSet set) => _missing.contains(set.id);

  /// [set]'s standing image, or null while it loads (a missing image loads
  /// the ronin's instead, see [effective]).
  static ui.Image? idleOf(FightSpriteSet set) {
    final use = effective(set);
    final got = _idle[use.id];
    if (got == null) load(use);
    return got;
  }

  /// Starts loading [set] (once); on a failure, the ronin's.
  static Future<void> load(FightSpriteSet set, {AssetBundle? bundle}) =>
      _loading[set.id] ??= () async {
        try {
          final data = await (bundle ?? rootBundle).load(set.idleAsset);
          final codec =
              await ui.instantiateImageCodec(data.buffer.asUint8List());
          _idle[set.id] = (await codec.getNextFrame()).image;
          loaded.value++;
        } catch (_) {
          if (set.id == roninSprite.id) {
            // Not even the ronin: nothing is drawn.
            return;
          }
          _missing.add(set.id);
          await load(roninSprite, bundle: bundle);
          loaded.value++;
        }
      }();

  static final Map<String, ui.Rect> _heads = {};
  static final Set<String> _headAsked = {};

  /// The head of [set]'s figure, a square in image pixels, for a card's
  /// portrait (v1.916): the whole figure, squared, for a creature drawn on a
  /// bigger canvas than its body (the vermin, hounds and golem), the top of a
  /// walking figure (a head and shoulders) otherwise. Null until the image is
  /// in and measured (then [loaded] counts once more).
  static ui.Rect? headOf(FightSpriteSet set) {
    final use = effective(set);
    final got = _heads[use.id];
    if (got != null) return got;
    final image = idleOf(use);
    if (image != null && _headAsked.add(use.id)) _measure(use, image);
    return null;
  }

  static Future<void> _measure(FightSpriteSet set, ui.Image image) async {
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    if (data == null) return;
    final w = image.width;
    final fw = set.frameWidth, fh = set.frameHeight;
    var minX = fw, minY = fh, maxX = -1, maxY = -1;
    for (var y = 0; y < fh; y++) {
      for (var x = 0; x < fw; x++) {
        if (data.getUint8((y * w + x) * 4 + 3) > 8) {
          if (x < minX) minX = x;
          if (x > maxX) maxX = x;
          if (y < minY) minY = y;
          if (y > maxY) maxY = y;
        }
      }
    }
    if (maxX < 0) return;
    final bw = (maxX - minX + 1).toDouble(), bh = (maxY - minY + 1).toDouble();
    final creature = set.drawScale < 1 || set.frameWidth > 48;
    final cx = minX + bw / 2;
    ui.Rect rect;
    if (creature) {
      final side = bw > bh ? bw : bh;
      rect = ui.Rect.fromCenter(
          center: ui.Offset(cx, minY + bh / 2), width: side, height: side);
    } else {
      final side = bw > bh * 0.5 ? bw : bh * 0.5;
      rect = ui.Rect.fromLTWH(cx - side / 2, minY.toDouble() - 1, side, side);
    }
    _heads[set.id] = rect;
    loaded.value++;
  }

  /// For tests: forget what was loaded.
  @visibleForTesting
  static void reset() {
    _heads.clear();
    _headAsked.clear();
    _idle.clear();
    _loading.clear();
    _missing.clear();
    loaded.value = 0;
  }
}
