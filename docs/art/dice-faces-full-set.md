# Die face textures: full set list (draft, nothing generated beyond the 4 samples)

Rule from the user: each die shows its own material (bamboo, wood, steel...), muted dark-fantasy ink tones, never vivid. Same cream double-line ink frame on all (applied by code, `art/pixellab-dice/ink_mix.py`), 48×48, calm middle for the 16 px glyph, **no dots, orbs or round spots** (the model draws them as pips; leave the word "die" out of prompts). Materials are the names in `lib/widgets/die_skins.dart`. 36 ids, 35 plates (starter_die and tally_die share Bone).

Done (sample): flame_die Ember, frost_die Ice, void_die Void glass, liora_die Living wood.

| Die id | Material | One-line look (muted ink tones) |
|---|---|---|
| starter_die, tally_die | Bone | worn pale bone, hairline cracks, grey-cream |
| iron_die | Riveted iron | dark steel plate, flat, a few rivet lines at the border only (no round rivets in the middle) |
| tide_die | Sea glass | grey-teal frosted glass, soft wave veins |
| storm_die | Stormcast | slate-blue cloud wash, a thin pale fork line at the edge |
| stone_die | Dwarven stone | grey-brown cut stone, mortar lines |
| shadow_die | Black lacquer | near-black lacquer, a faint grey brush sheen |
| holy_die | Ivory and gold | dull ivory, thin gold inlay lines at the edge |
| berserker_die | Blood-iron | dark iron with dried-blood red streaks |
| arcane_die | Rune crystal | deep indigo crystal, thin rune strokes at the edge |
| huntsman_die | Antler and oak | dark oak grain, antler-bone inlay strip |
| vess_die | Tide-crystal, ink | ink-blue crystal, ink-wash veins |
| grosh_die | Tusk | yellowed ivory, deep cracks |
| hound_die | Black and white coat | ink black and white fur strokes |
| apprentice_die | Chalk | chalky pale grey, chalk scratch lines |
| sage_die | Sky-glass | dusk blue glass, faint star lines at the edge (lines, not dots) |
| tobin_die | Reliquary bronze | dark bronze, worn engraved border |
| malrik_die | Rust | brown-orange rust flakes, pitted iron |
| gambler_die | Casino ivory | cream ivory, a thin dark red felt line at the edge |
| twinfang_die | Bone and fang | yellow-grey bone, two curved fang strokes at the edge |
| bulwark_die | Tower stone | cold grey ashlar blocks, heavy mortar |
| pilgrim_die | Wayworn wood | weathered pale wood, scuffed grain |
| tempest_die | Thunder iron | blue-black iron, a thin amber crack line at the edge |
| ossuary_die | Bone mosaic | small pale bone tiles, dark grout |
| vigil_die | Candle wax | dull amber wax, melted drip lines at the edge |
| tearglass_die | Tear-glass | dark teal glass, a long vertical crack |
| headsman_die | Black iron, red | black iron with a deep red edge line |
| greenwood_die | Greenwood | dark green bark, moss strokes at the edge |
| chorus_die | Silver bell | dull silver, a curved engraved line |
| lantern_die | Lantern brass | dim brass, thin lattice lines |
| cinder_die | Banked coal | black coal with a faint dull-red crack |
| court_die | Mire green | murky green-brown mud and reed strokes |
| bamboo (new, if wanted) | Bamboo | olive-green bamboo stems with joints, dark ink ground |

## Cost
- 35 plates now, 4 done, **31 to make** (32 with a bamboo die).
- Generations: 1 per plate, plus retries. The sample needed 8 for 4 plates (the model drew orbs), so plan **about 1.6 per plate: about 50 gens** for 31 plates, 8 to 10 with the "no dots" prompt on already-known-risky materials (glass, crystal, iron, brass).
- **Cheaper, by families (about 20 gens):** 12 base textures by PixelLab (stone, iron, wood, bone, glass, bronze/brass, wax/ivory, lacquer, fur, silver, mud, bamboo), about 1.6 each = about 20 gens; the other plates are recolours and edge variants of the family base made by code (0 gens), e.g. iron → blood-iron, black iron red, thunder iron, rust; wood → huntsman, wayworn, greenwood, living wood; glass → sea, sky, tear, void, rune crystal, tide-crystal. Less distinct than 31 separate textures, but the materials still differ.
- No PixelLab calls until the Manager's go and a cap.
