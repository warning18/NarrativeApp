# Skill animations: list and price (text only, nothing bought)
Rule: one art per skill. The animation comes first; the skill's picture is its strongest frame, never a separate drawing.
Look: brutalist stone mass + ink (B of `art/handoff/style-test/`, with some of A's ink), the five animated skills (`art/handoff/new-skills/`, frames in `style-test/frame_*`) as the reference. Effect only: no person, no symbol, no halo on brush or ink; each people keeps its colour; native pixels.

## How one animation is made, and what it costs (PixelLab receipts, read from the tools' own price text)
1. First frame: `create_image_pixen` 64x64 transparent, stone+ink prompt as `art/pixellab-style/gen.py`: **1 generation**.
2. Clip: `animate_image` from that frame, 8 frames, 64x64, action text = the movement: **2 generations** (ladder: 8 frames up to 128x128 = 2; 4 frames = 1). Earlier small clips were billed 1; I quote the ladder, and the first receipt of a series tells the truth.
3. Free, by hand: pick the strongest frame as the picture (192 = 64 x3), redraw the 16 px silhouette-first, palette-snap, and build the page-size GIF for checking.
**= 3 generations per skill, 1 if nothing is retried and the clip reads 1.** A retry of the first frame is +1, of the clip +2 (the test's 19 first tries + retries gave roughly one retry in three drawings: budget 4 per skill on average if quality is the same as the style test). Clips drift (the outline and ground line wobble): I fix this by hand, free, and say so when it does not hold.

## Series 1: the 20 powers of Troll, Naga, Human, Voidkin (5 callings each). Goblins wait.
Each line: what moves (start > strike > after); the icon = the strongest frame (strike, effect at full size, in the middle of the clip, frames 4-5 of 8).
| id | what moves | icon frame |
|---|---|---|
| warrior_troll_rite | a stone crescent slab swings in from the left > cuts through, chips fly off > chips fall, a thin pale trail | the cut at full arc |
| ranger_troll_volley | bolts/stone spikes rise from the floor in a row > all planted > dust settles | all planted, dust up |
| rogue_troll_faces | cracks open in a stone wall > three slab faces slide out > they sink back | the three faces out |
| cleric_troll_song | a low ring of stone dust pulses out of the ground > a standing slab hums, rings widen > fade | widest ring |
| mage_troll_rite | rune-scratched slab lifts > splits and opens with light > shards drift | the split, light inside |
| warrior_naga_wave | a wave of black water-ink rises > curls and crashes > foam falls back | the curl at its crest |
| ranger_naga_roots | thin roots break out of the ground > whip up and knot > retreat | the knot at full height |
| rogue_naga_quicksand | the floor ripples > sinks into a spiralling pit > closes | the open spiral |
| cleric_naga_balm | a pool rises as a soft column > spills in slow drops > settles | column at full height |
| mage_naga_tide | a disc of water pulls in > bursts out in a ring > ripples | the burst |
| warrior_human_vow | one clean curved cut draws across > the air stays split > the light line fades | the full cut |
| ranger_human_mark | a target ring draws itself > a bolt lands in the middle > ring flickers | bolt in the ring |
| rogue_human_untouched | a streak passes, afterimages peel off > they scatter > the streak is gone | three afterimages |
| cleric_human_protect | a slab wall rises in front > the blow breaks on it, sparks > wall stays | the impact on the wall |
| mage_human_speak | ink words (strokes only, no letters) gather > release a wave > strokes fade | the release |
| warrior_voidkin_blow | a slab is struck > splits along a violet crack > the halves drift apart | the split, gap open |
| ranger_voidkin_shot | a pinpoint of violet pulls the air in > a single line shoots > a small hole stays | the line mid-flight |
| rogue_voidkin_memory | a slab face blurs into earlier positions > the ghosts snap back > a cut line remains | ghosts at widest |
| cleric_voidkin_wound | a cut opens in the air > light drains in violet drops > it closes | the cut open |
| mage_voidkin_ink | ink spreads on the floor > rises as a black tongue > drips back | the tongue at full height |
**Troll day and night:** one animation per power serves both: the day pictures are the same shapes in the gold ramp (as cleric/mage already are); I recolour the frames by hand (free) for the day version. A second animation (+3 each, 15) is only needed if you want day warrior/ranger/rogue to move differently from night: not recommended.
**Count:** 20 skills x 3 = **60 generations** (quoted on the ladder); realistic with retries **about 80**; floor (clips at 1, no retry) 40.

## Series 2 (later): the Tower's other skills, grouped by kind
`assets/gamedata/skills.json` has 166 skills over 29 effect kinds (`vfx`): radiance 12, heal 11, stone_shield 10, void_rift 9, shout 9, flame 9, shadow 8, pierce 8, heavy_slash 8, shield 8, arrow 6, impact 6, splash 6, poison 5, holy_fire 5, lightning 5, quake 4, drain 4, frost 4, slash 4, fireball 3, wind 3, whirl 3, smoke 3, volley 3, claw 3, mana 3, bolt 2, meteor 2.
- **Plan A, one animation per kind, tinted by hand per element (free) for the skills of that kind:** 29 kinds x 3 = **87 generations** (about 115 with retries). The 5 kinds already animated by hand (pillar=flame/holy_fire family, rain=volley/arrow, sword=radiance, brush=shadow/ink, hammer=heavy_slash/impact) count as reference, so 24 to draw = **72** (about 95).
- **Plan B, one animation per skill:** 166 x 3 = **498** (not recommended: most skills of one kind would be the same picture).
Grouping by kind: fire (flame, fireball, holy_fire, meteor) 4; light (radiance, heal, mana) 3; shields/guards (shield, stone_shield) 2; blades (slash, heavy_slash, pierce, claw) 4; ranged (arrow, volley, bolt) 3; impact/earth (impact, quake) 2; water/ice/wind (splash, frost, wind, whirl) 4; dark/void (void_rift, shadow, drain, smoke, poison) 5; voice/lightning (shout, lightning) 2; = 29 with the remainder folded in.

## Three tests to buy first, as different as possible (at most 15 generations)
1. **warrior_troll_rite**: hard stone, one big sweeping arc, cold blue (tests the slab mass and the chips).
2. **rogue_naga_quicksand**: the ground itself, a spiral that opens and closes, cyan (tests a flat-on-the-floor effect, not a strike).
3. **mage_voidkin_ink**: ink on the floor rising as a black tongue, violet lilac (tests ink-first, soft edges, the weakest of the tool).
Cost: 3 x (1 + 2) = **9**, with one retry of a first frame each at most +3 = **12**, margin to **15** for one clip retry. I read the first receipt and stop if it does not match. Deliverable for each: the GIF at fight size on the dark ground, the strongest frame as 192/64/16, and an honest note on drift.
