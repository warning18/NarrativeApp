part of 'painted_fx.dart';

// The merged skills' effects (2.10.449, the user: "the final design, not each
// skill"): each merged skill keeps its own effect, and its two originals
// show IN it, at the same place and the same instant, by one rule: the first
// original's painted strip under it (its ground, its light), the second's
// over it at the moment the blow lands. Strips the game already has, tinted
// by the merged skill's element; same length as the merged effect; nothing
// added on the hit beyond the strips. A chain shows them on its last burst.

/// Whether the merged skills show their originals (tests and the before
/// pictures turn it off).
bool mergedFxOn = true;

/// The merged skills whose effects carry their originals (the Tower's copies
/// answer through painted_fx.dart's _towerCopies).
/// The Tower's own Venomous Ambush (the user's pick, 23 December): two
/// crossing cuts of Backstab's blade, the poison bursting where they cross.
PaintedFx towerVenomFx() => const PaintedFx('show_venom_cross', 'Earth');

const Set<String> mergedFxSkills = {
  'venomous_ambush',
  'wrath_of_dawn',
  'arcane_convergence',
  'blazing_shadow',
  'unbreakable_will',
  'bastion_of_stone',
};

/// [base], the merged skill [id]'s own plan, with its originals in it.
PaintedPlan mergedPlanOf(
  String id,
  PaintedPlan base, {
  int step = 0,
  int split = 1,
}) {
  // A chain (the rain of swords, the pillars): on its last burst only.
  if (split > 1 && step < split - 1) return base;
  final i = base.impactMs;
  final end = base.ms;
  int clip(int t) => t.clamp(0, end);
  return switch (id) {
    // The serpent (its own) strikes with Backstab's blade: one clean cut at
    // the impact, and Poison Blade's venom drips from it, larger.
    'venomous_ambush' => base.withLayers(
        over: [
          PaintedLayer('fx_pierce', clip(i - 110), clip(i + 660), scale: 1.1),
          PaintedLayer('fx_poison', i, clip(i + 880), scale: 1.05),
        ],
      ),
    // The swords of light (its own) fall inside Holy Light's column, and
    // Smite's sun bursts as the last one lands.
    'wrath_of_dawn' => base.withLayers(
        behind: [
          PaintedLayer(
            'fx_aura_radiance_shaft',
            0,
            end,
            scale: 1.1,
            fadeFrom: clip(i + 300),
          ),
        ],
        over: [PaintedLayer('fx_radiance', i, clip(i + 880), scale: 1.0)],
      ),
    // The great pillar (its own) strikes through Arcane Focus's swirl.
    'arcane_convergence' => base.withLayers(
        over: [
          PaintedLayer('fx_wind', 0, end, scale: 1.5, fadeFrom: clip(i + 400)),
        ],
      ),
    // Fireball's comet and burst (its own) carry Shadow Step's shadow: it
    // wraps the burst where it lands.
    'blazing_shadow' => base.withLayers(
        cuts: [
          // Shadow Step's mark: a wide violet slash with a light edge, in
          // front of the burst and violet the whole time (the manager's notes).
          // Off the foe's centre, under the Burn's ember (drawn above every
          // effect), so the whole blade reads.
          PaintedStroke(
            clip(i - 90),
            clip(i + 70),
            const Offset(-0.95, -0.3),
            const Offset(0.55, 0.95),
            0.24,
            core: _shadowViolet,
            edge: _shadowEdge,
            tail: 520,
            hold: true,
          ),
        ],
      ),
    // The shield (its own) rises on Second Wind's and Human Resolve's
    // healing light.
    'unbreakable_will' => base.withLayers(
        over: [
          PaintedLayer('fx_heal', 0, end,
              scale: 1.3, fadeFrom: clip(end - 300)),
        ],
      ),
    // The giant's foot (its own) lands, and Stoneskin's ring of slabs closes
    // around the hero (Iron Stance's footing).
    'bastion_of_stone' => base.withLayers(
        behind: [
          PaintedLayer('fx_aura_stone_slabs_lit', clip(i - 160), end,
              scale: 1.5),
        ],
        over: [
          PaintedLayer('fx_aura_stone_ring_lit', clip(i - 80), end, scale: 1.7),
        ],
      ),
    _ => base,
  };
}

/// Blazing Shadow's slash: Apollo's violet, its light edge.
const Color _shadowViolet = Color(0xFF7A3AA8);
const Color _shadowEdge = Color(0xFFD8B8F0);
