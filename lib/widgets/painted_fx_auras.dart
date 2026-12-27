// The hero's own buffs as auras (the user: "skills enhancing the player should
// be more like an aura from the ground or the top surrounding the player",
// "please generate it with pixel art", 10 December): mana a blue glow rising
// from the floor, a heal a shower of light from above, a shield a shield and a
// dome on the hero whose size follows the block amount, a stone stance slabs
// rising and locking, radiance a shaft of light with a halo, a shout rings on
// the ground with embers.
//
// Art paints the strips; this is the wiring, ready to take them. It stays OFF
// ([paintedAurasOn]) until the files are in assets/visuals/pixel_fx/, so the
// buffs keep their current painted strips meanwhile; the day Art's files land
// the flag turns on and nothing else changes. The strips follow the painted
// effects' convention (see painted_fx.dart): nine frames in a row, frame 0 the
// still and 1 to 8 the animation, 96 pixels square, bottom-anchored when the
// layer stands on the floor (the feet layers), four brightness runs so an
// element's ramp can recolour them (the shouts); the strips of the list
// [auraStrips] are the files.
part of 'painted_fx.dart';

/// Art's aura strips are in: the hero's buffs play them. Off until they land.
const bool paintedAurasOn = true;

/// The hero-buff effects that become auras: the old painted effect -> its aura.
const Map<String, String> _auraOf = {
  'mana': 'aura_mana',
  'heal': 'aura_heal',
  'shield': 'aura_shield',
  'stone_shield': 'aura_stone',
  'radiance': 'aura_radiance',
  'shout': 'aura_shout',
};

/// Every strip the auras draw (the files Art delivers, 9 frames of 96 each).
const List<String> auraStrips = [
  'fx_aura_mana_floor',
  'fx_aura_mana_rise',
  'fx_aura_heal',
  'fx_aura_shield',
  'fx_aura_stone_ring',
  'fx_aura_stone_slabs',
  'fx_aura_radiance_shaft',
  'fx_aura_radiance_halo',
  'fx_aura_shout_rings',
  'fx_aura_shout_embers',
];

/// The shouts that rally rather than war: the light's ramp; the rest the
/// fire's.
const Set<String> _rallyShouts = {
  'rallying_shout',
  'spell_rally_the_line',
  'ranger_horn_call',
  'human_diplomacy',
  'warrior_writ_banner',
  'warrior_rally_cry',
};

/// [base] (a hero buff of the map) as its aura, or [base] itself when it has
/// none (a strike, a foe's skill, the giant foot...).
PaintedFx auraFxOf(String skillId, PaintedFx base) {
  final aura = _auraOf[base.effect];
  if (aura == null || !base.onHero) return base;
  final element = aura == 'aura_shout'
      ? (_rallyShouts.contains(skillId) ? 'Light' : 'Fire')
      : base.element;
  return PaintedFx(aura, element, onHero: true, warm: base.warm);
}

/// How big the shield and its dome play for a block of [block] points on a hero
/// of [maxHealth]: from 0.7 for a scratch of a guard to 1.5 for a quarter of
/// the hero's health and more. Display only: the number is the one the rules
/// give.
double auraSizeOf(int block, int maxHealth) {
  final share = maxHealth <= 0 ? 0.0 : block / maxHealth;
  return 0.7 + 0.8 * (share / 0.25).clamp(0.0, 1.0);
}

/// The plan of the aura [effect]: its layers, in ms at x1.
PaintedPlan auraPlanOf(String effect) {
  switch (effect) {
    case 'aura_mana':
      return const PaintedPlan(
          1300,
          120,
          [
            PaintedLayer('fx_aura_mana_floor', 0, 1300, move: PaintedMove.feet),
            PaintedLayer('fx_aura_mana_rise', 0, 1300, move: PaintedMove.feet),
          ],
          still: 'fx_aura_mana_rise');
    case 'aura_heal':
      return const PaintedPlan(
          1400,
          200,
          [
            PaintedLayer('fx_aura_heal', 0, 1400, scale: 1.0, alpha: 0.72),
          ],
          still: 'fx_aura_heal');
    case 'aura_shield':
      return const PaintedPlan(
          1300,
          120,
          [
            PaintedLayer(
              'fx_aura_shield',
              0,
              1300,
              sized: true,
              pulse: true,
              fadeFrom: 1000,
            ),
          ],
          still: 'fx_aura_shield');
    case 'aura_stone':
      return const PaintedPlan(
        1500,
        500,
        [
          PaintedLayer('fx_aura_stone_ring', 0, 1500, move: PaintedMove.feet),
          PaintedLayer(
            'fx_aura_stone_slabs',
            200,
            1500,
            move: PaintedMove.feet,
            fadeFrom: 1200,
          ),
        ],
        still: 'fx_aura_stone_slabs',
        script: 'stone_lock',
      );
    case 'aura_radiance':
      return const PaintedPlan(
          1500,
          300,
          [
            PaintedLayer('fx_aura_radiance_halo', 0, 1500,
                move: PaintedMove.feet),
            PaintedLayer(
              'fx_aura_radiance_shaft',
              0,
              1500,
              move: PaintedMove.feet,
              scale: 1.3,
              alpha: 0.78,
            ),
          ],
          still: 'fx_aura_radiance_shaft');
    case 'aura_shout':
      return const PaintedPlan(
          1100,
          150,
          [
            PaintedLayer(
              'fx_aura_shout_rings',
              0,
              1100,
              move: PaintedMove.feet,
              scale: 1.4,
            ),
            PaintedLayer('fx_aura_shout_embers', 0, 1100,
                move: PaintedMove.feet),
          ],
          still: 'fx_aura_shout_rings');
  }
  throw ArgumentError('no aura plan for $effect');
}
