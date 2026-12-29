# Catalogue of generated assets

One row per PixelLab generation made by the Art session: prompt, seed, model, size, cost, date, and the app element it is for.
Style suffix for backgrounds: "16-bit pixel art, flat colour with a dark ink outline, muted warm palette, no text, no characters, no UI"; view `side`, `medium detail`.

| File | For | Model | Size | Seed | Cost | Date | Prompt (before the suffix) |
|---|---|---|---|---|---|---|---|
| `art/pixellab-backgrounds/tower_band2.png` (raw: `raw2/b2`) | Tower floor background, floors 11 to 20 | pixen | 180x320 | 11 | 1 | 2026-11-10 | pixel art, interior of a round stone tower room higher up, cold blue-violet masonry, two narrow arched windows with pale moonlight, iron brackets with a single guttering torch, a stair curving up the wall, empty stone floor in front, mostly dark so UI text stays legible |
| `art/pixellab-backgrounds/tower_band3.png` (raw: `raw2/b3`) | Tower floor background, floors 21 to 30 | pixen | 180x320 | 11 | 1 | 2026-11-10 | pixel art, top of a ruined round stone tower, cracked dark masonry, a broad broken opening onto a night sky with a few stars and drifting ash, embers glowing in an iron brazier, empty stone floor in front, mostly dark so UI text stays legible |
| `art/pixellab-backgrounds/tower_band1.png` | floors 1 to 10 | pixen | 180x320 | 11 | 1 (earlier, Manager) | earlier | the earlier `tower_s11`, quantized |

Quantized with PIL median cut to 24 colours, no dither, saved as 8-bit palette PNG. Balance 1331.5 before, 1329.5 after.

## Pilots (design boards validated by the user, 2026-11-10)

### Characters (v3, from text, 8 directions each, only `west` kept; no seed exists for create_character)
Cost: 2 generations each (v3, up to 88 px), 12 in total. Balance 1329.5 before, 1317.5 after. Raw: `art/pixellab/pilots/<id>/Idle/rotations/`; staged palette PNG8 (32 colours, transparent): `art/pixellab/pilots/staged/<id>_idle_west.png`. Common suffix: "muted warm palette, dark ink outline, flat colour, side view facing west, no text"; mode v3, view side, outline single color black outline, detail medium.

| Staged file | For | Canvas | PixelLab id | Description (before the suffix) |
|---|---|---|---|---|
| `iron_golem_idle_west.png` | enemy `iron_golem` | 60x60 | 3424606c-7557-4086-8734-47146ed6dab4 | hulking iron guardian golem built by an old church, riveted dark grey iron plates, rust streaks, a dim amber glow in the visor slit, heavy fists, a rune-etched chest |
| `void_sovereign_idle_west.png` | enemy `void_sovereign` | 60x60 | 7ae33aa4-9428-4ea7-adf8-0461bd0cbf24 | tall ominous void sovereign, a robed crowned figure of black glass and violet void light, long torn cloak, a faint purple glow in the hollow eyes, regal and dreadful |
| `lysa_idle_west.png` | NPC `lysa` | 48x48 | 364a48ef-e7c6-440c-89f5-30c1108565e9 | young girl, the hero's younger sister, plain brown wool dress, a worn grey shawl, tied-back dark hair, thin and wary, poor harbour town clothes |
| `renn_idle_west.png` | NPC `renn` | 48x48 | a02561e0-85e5-4903-af4e-ca1e9e8090cc | stern Inquisition customs officer, white and grey coat with a lantern emblem, dark cap, ledger under one arm, cold hard expression |
| `kelda_idle_west.png` | companion `kelda` | 48x48 | dcc7dd9a-f799-4004-8a69-aa5d826d10c9 | stout dwarf woman warrior, braided red hair, iron round shield and short axe, riveted brown leather and iron plate, grin |
| `sable_idle_west.png` | companion `sable` | 48x48 | afc30f43-afd8-4b20-ada0-287f623d3177 | lean human rogue woman, hooded dark grey cloak, short black hair, leather jerkin, dagger at the belt, sly look |

Notes for UX-2: the PixelLab frames are exactly the canvas size (no extra margin). Feet are near the bottom edge: measure the foot inset per sprite in the table. The void sovereign reads gold and black more than purple; the 'void' accent is only in the glints.

### Banners (no generation; exact pixel edit of today's files)
Cost 0. `art/pixellab-banners/clan_{dominion,oni}_{rim,rim_folds}.png`: only the first cloth pixel inside the left outline (`#8A6B43`, the rod's brass) and, for `rim_folds`, a faint fold dot (`#332B22`) every second row 4 px inside each edge. Emblem, rod, hem, accents and the 64x128 size are untouched. A PixelLab `edit_image` costs 10 generations per banner and may redraw the emblem; it was not used. Not yet staged for `assets/`.

### Round 1 rest: chests, panels and button, die skin, chapter strips (all in `art/pixellab-pilots/`, see its `index.json`)
Balance 1317.5 before, 1288.5 after: **29 generations** (6 chests x 1, die 1, 2 chapter strips x 1, 2 `create_ui_asset` x 10). Nothing is wired into the game. Raw downloads are in `art/pixellab-pilots/raw/`; review files in `pixellab/` (palette PNG8) with today's crop in `today/`.
- Chests: pixen 32x32, seed 5, no background; one prompt per tier and state.
- Panel + button: one `create_ui_asset` call per surface (dark `#1F1C23`, parchment `#EAE0C9`, the app's real `surfaceContainer` tokens, not the board mock's `#3B3743`), seed 21, palette-locked, style reference = the stitched-ink mock of the board. The button on the parchment sheet had the word "BUTTON" written in it; it is painted out in the review file.
- Die: pixen 64x64, seed 7. One fixed isometric cube (no rotation, no numbers).
- Chapter strips: pixen 160x56, seed 3; they are much more detailed than today's code strips.

## Round 2 (after the user's marks on round 1), `art/pixellab-pilots/round2/`
Balance 1288.5 before, 1267.5 after: **21 generations**. Nothing wired.
- Renn, 3 candidates (A greatcoat and peaked cap, B bald toll collector with apron, C black wide-brim hat and cloak): `create_character` v3, 2 each = 6.
- Open chests (wooden and iron, 2 tries each): `edit_image_pixen` with the approved closed chest as the input, 1 each = 4. Gold open kept as approved.
- Dice in the Ember skin (blank faces): d4, d8, d10, d12, d20 and the d6 bone and iron skins, pixen 64x64, 1 each = 7; retries for d12 and d20 (the first tries read as diamonds) = 4, of which two (`d12_c`, `d20_c`, seeds 9) were not kept (flames around the die). Raw files of all are in `round2/raw/`.
- Banners: 3 stronger versions of the Dominion banner by exact pixel edit (0 generations), `round2/banners/`.
Seeds: chest edits 41 and 42; dice 7 (retries 8 and 9). Prompts per file: `round2/index.json`.

## Round 3: simple dice bodies (`art/pixellab-pilots/round3/`)
The user: the game draws the skill glyph on each face, so the body must be simple. One skin for the set: plain warm bone, three flat tones, thin dark outline, no texture, cracks, runes or marks. 16 generations (balance 1267.5 to 1251.5), pixen 64x64, 1 each, seeds 11 to 16, views side or high top-down per `round3/index.json`. Chosen: d4 (`d4_c`), d6, d8, d12 (`d12_c`), d20 (`d20_a`). The d10 is NOT solved: 5 tries read as a d20, a spiky bipyramid with small faces, or a hexagon (a d6 from above). Resting bodies only: a PixelLab body cannot rotate, so the code keeps the roll. Nothing wired.

## Round 5 (user: dice approved with icons on the faces, Dominion v2): no generation
- `docs/art/boards/dice-with-skill-icons.png`: the five approved bone dice (d4 `d4_c`, d6, d8, d12 `d12_c`, d20 `d20_a`) drawn at 2x with real skill icons (fireball, power_strike, mage_frost_nova, cleric_holy_light, rogue_backstab, warrior_shield_bash, ranger_aimed_shot, second_wind) composited on each face large enough for a 16 px icon; the d10 stays the code painter. Free PIL composite.
- `art/pixellab-banners-v2/`: the Dominion v2 treatment (folds, brighter brass rod and finials, woven accent hem) applied by exact pixel edit to all 13 `clan_*` banners, 64x128 palette PNGs, plus `docs/art/boards/clan-banners-v2.png` (today vs v2). Staged only: `assets/visuals/banners/` is untouched.

## Round 4: panels and buttons, three new directions (free pixel drawing, 0 generations)
`art/pixellab-pilots/round4/` (`index.json`, `<direction>/<dark|parchment>/panel_<state>.png` 48x32 and `button_<state>.png` 40x16, states normal, pressed, disabled, lit) and `docs/art/boards/round4-*.png`. Real tokens: dark surface `#1F1C23`, parchment `#EAE0C9`, panel corner 10 dp and button corner 4 dp (art px = 2 dp: 5 and 2 px), gold primary buttons. A: double ink line with corner stitches. B: worn leather/parchment edge (ragged 3-tone edge, rivets). C: flat pixel frame with 1 px highlight and shadow bevel. Nine-slice corner 6 px (panel), 4 px (button). Round 1's stitched ink was not chosen. Balance unchanged, 1251.5.

## Round 6: next enemies and fight backgrounds (nothing wired)
Balance 1251.5 before, 1227.5 after: **24 generations**.
- Enemies (`art/pixellab-enemies2/`, `index.json`, sheet `docs/art/boards/enemies-round2.png`): `create_character` v3 at 60 px, 2 generations each, for tear_herald, white_admiral, bone_warden, inquisition_high_warden, cultist_acolyte, hollow_reflection (12); `create_image_pixen` 60x60, 1 each, for void_hound and void_wisp (2; seed 21). The void_hound came out as a wolf head, not a full hound. Staged palette PNG8 (32 colours) in `staged/`, raw in `raw/`. Ranking reasons are in the index (bosses and wardens first, then the most met in the data: void_hound 23 references, cultist_acolyte 18, void_wisp 17, hollow_reflection 15).
- Fight backgrounds (`art/pixellab-backgrounds/fight/`, `docs/art/fight-backgrounds.md`, sheet `docs/art/boards/fight-backgrounds.png`): `create_image_pixen` 180x320, seeds 11 and 12, 10 generations.

## Dice 40 px cuts (no generation)
`art/pixellab-pilots/final/dice/die_{d4,d6,d8,d12,d20}_bone_40.png`: the 44 px recipe at 40 px for the companion page's tile (user chose B: bone body on the die's own skin tile). Free PIL cut from `round3/pixellab`, PNG8 (`tool/png8.py --check`: 0 to convert). Balance unchanged, 1251.5.

## Story scene backgrounds (user: "add some backgrounds to important scenes you see fit")
`art/pixellab-scenes/` (raw, `staged/` PNG8, `index.json`), sheet `docs/art/boards/story-scenes.png`. Six of the 74 story locations by node count and weight: cove_camp (39 nodes), saltmouth_wharf (22), hollow_shore (15), candlehold_throne_room (9), black_hold_cells (6), alster_lower_town (the prologue). `create_image_pixen` 240x100, seeds 3 and 4, 1 generation each = **12** (balance 1187.5 to 1175.5). Recommended pick per scene is in the index. Nothing wired.

## Intro redraw (user: "redraw also the intro animation, propose 2 versions")
`art/pixellab-intro/` (raw, `staged/`, `index.json`), `docs/art/intro-redraw.md`, sheet `docs/art/boards/intro-redraw.png`. Four plates x two versions (A "Alster in ashes", B "The night of the shells") x two seeds (5 and 6), `create_image_pixen` 180x320, 1 generation each = **16** (balance 1175.5 to 1159.5). Nothing wired.

## Skill animations pilot (user: "now propose new skills animations")
`art/pixellab-vfx/` (raw frames, `staged/` strips 432x48, `gif/`), `docs/art/design-skill-effects.md`, sheet `docs/art/boards/skill-effects-pilot.png`. 6 styles (flame, frost, lightning, heal, void_rift, shield): `create_image_pixen` 48x48 first frame (seed 61) + `animate_image` 8 frames (9 with the input), 2 generations each, plus 1 test animation of the flame = **13** (balance 1159.5 to 1146.5). The 9 frames beyond the 4 returned inline come from `https://api.pixellab.ai/mcp/images/<job>/download?index=0..8`. Nothing wired.

## Harmonised icons, all 289 (0 generations)
`art/pixellab-icons/harmonised/` (skills 157, items 132), one ink + 63-colour palette, same names and sizes. Sheets `docs/art/boards/icons-harmonised-*.png`. Not wired.
## Skill effects, rawer amendment (0 generations)
Strips `art/pixellab-vfx/staged-rawer/` (flame, frost, lightning, heal, void_rift, shield), made by `rawer_gen.py` from the pilot strips: 24x24 grid x2, 5 colours + ink, no glow. Sheet `docs/art/boards/skill-effects-rawer.png`. Not wired.

## Balance
16 November 2026: the user confirmed the PixelLab allowance was reset. `get_balance`: 1958 generations left of 2000 (42 used since the reset: 30 for the card tiers, 12 for epic and legendary). Earlier figures in these docs (796.5 and so on) are from the previous period.


## Tower pouch emblems (1 Dec 2026)
Six clan pouches (dominion, vigil, compact, mire, crows, penitents), 96x64 cut paper, wide banner with the original clan emblem at 1/2 scale, dark cloth (red for Crows), clan-colour touches. Hand-off: `art/pixellab-cutpaper/tarot/pouch/handoff_clans/`. Prompts and seeds: `art/pixellab-cutpaper/tarot/pouch/gen.py` (seeds 81 to 88), tones and method: `docs/art/clan-tones.md`. 22 gens in all (clan 4, training 3, six clans 9, dominion and compact redo 4, mire and compact 2); training emblems not used. The rest is code: recolour, touches, wider banner, original emblems.

## Tower death recap vignette "the fall" (1 Dec 2026)
`art/pixellab-tower-set/handoff/events/event_fall.png`, 96x64 cut paper, five tones plus red: a fallen black helmet on cracked stone, a snapped sword, a torn red cloth scrap. Prompt and seeds: `art/pixellab-tower-set/fall/gen.py` (seed 91 first try, 92 stair, 93 helmet, kept). 3 gens in all (the first two, a murky heap and a stair too close to the setback picture, are kept as `fall_v1.png` and `fall_stair_v2.png`). Board: `docs/art/boards/tower-fall.png`. For the death recap on the lose screen.

## Tower door icons, 16x16 (2 Dec 2026)
`art/pixellab-doors/handoff16/door_<event|market|rest|elite>_16.png`, handed to UX. PixelLab `create_image_pixen`, 16x16 (the smallest it accepts), `no_background`, black outline, prompt "a simple icon, few colours, low detail, bold silhouette, thick near-black outline, flat colours, no text, centred, " + the object (a bold white question mark with a dot; a gold coin, a round disc with a darker rim; a small campfire, orange flame on two brown logs; a red skull with two dark eye holes); seed 141; Apollo snap, no resize. 4 gens. The earlier tries stay in the repo: the 24 px PixelLab set (`handoff/`, seeds 131 and 132, 5 gens) and the code-drawn set (`final/`, 0 gens). Doors total 9 gens. Rail box 16x16 at 1x; card sign at 2x (32 px). Board: `docs/art/boards/tower-doors-16.png`; note: `docs/art/tower-doors.md`.

## Tower rule card pictures with PixelLab (2 Dec 2026), held
Six 96x64 cut-paper pictures replacing the code-drawn ones: `art/pixellab-cutpaper/tarot/rare/final/` (`rare_overflow`, `rare_spare_die`, `rare_grudge`, `rare_hexborn`, `fuse`, `rare_rule`, same names as `assets/visuals/tower_cards/`). `create_image_pixflux` 96x64, lineless, flat, low detail, cut-paper prompt of the event vignettes (`art/pixellab-cutpaper/tarot/rare/gen.py`); seed 151 (overflow, hexborn, fuse, rule) and 152 (spare_die2, grudge2 retries); five tones plus red (`snap.py`). 8 gens (6 + 2 retries). Board: `docs/art/boards/tower-rare-cards.png`. Held for the user's pick.

Update (2 Dec 2026): the user approved the set; hexborn was retried once (seed 153, 1 gen, "a plain round coin ... one thin black crack ... a big solid red five-pointed star"): bolder and cleaner, kept as `rare_hexborn.png` (the first try is `rare_hexborn_v1.png`). Total 9 gens (the Manager raised the cap by 1). Handed to UX: `art/pixellab-cutpaper/tarot/rare/final/`, six files, names as in `assets/visuals/tower_cards/`; they replace the code-drawn ones. Board: `docs/art/boards/tower-rare-cards-final.png`.

## Hero idle and walk animations (5 Dec 2026)
`art/pixellab-hero-anim/final/` (25 idles of 4 frames, 20 walks of 6 frames, 48x48, hero palette), GIFs in `final/gifs/`, board `docs/art/boards/hero-idle-walk-all.png`, brief `docs/art/handoff-ux-hero-anim.md`. PixelLab `animate_character`: idle = template `breathing-idle` east (1 gen each); walk = skeleton-v3 `walking` east (3 gens each, west by mirror). Scripts `art/pixellab-hero-anim/batch.py` and `post.py`. Cost: sample 4 (human warrior idle, elf warrior idle and two template walks) + skeleton-v3 test 3 + batch 80 (23 idles + 19 walks x 3) = 87 gens; the batch alone was 80 of its cap of 85.

## Die face plates, sample (Dec 2026)
flame, frost, void, liora: 48×48, pixflux, Apollo forced, lineless basic shading. Prompts in `art/pixellab-dice/gen.py` (seed 11; flame and void retry seed 23). 6 gens. For: die face background under the glyph (UX mock). Files `art/pixellab-dice/handoff/`.

## Die face plates, full set by families (Dec 2026)
12 base material textures by PixelLab (`art/pixellab-dice/gen_fam.py`; pixflux 48×48, Apollo forced, lineless basic shading, seed 81; glass, lacquer and fur retried with the "nothing round" prompts at seed 97): stone, iron, wood, bone, glass, bronze, wax, lacquer, fur, silver, mud, bamboo. **15 gens** (12 + 3 retries) of the cap 24. The fur retry failed (a framed pattern), so the hound's fur is drawn by code. Raw in `art/pixellab-dice/raw/fam_*`, jobs `jobs_fam.json`. Then by code (0 gens, `art/pixellab-dice/fam_mix.py`): per die a six-tone ramp (dark, mid, light), calm middle, detail toward the edges, the cream double-line ink frame, and a thin accent line for holy (gold), gambler and cinder (red), tempest (amber), headsman (red). 36 plates in `art/pixellab-dice/handoff_mix/<die_id>_face48_mix.png` (tally_die = starter_die), plus `bamboo_tex_face48_mix.png` (texture only, no die uses it). Board: `docs/art/boards/die-faces-full-set.png`.

## Die face material frames (Dec 2026, 0 gens)
5 px frames (stronger, Dec 2026) drawn by code (`art/pixellab-dice/frames.py`), one style per family, in each die's own ramp, lines and strips only (no studs): iron riveted strips (dashed line), wood grain rim, bone worn chipped rim, glass bevel (light top-left, dark bottom-right), bronze engraved dashes, wax smooth rim with short drips, lacquer thin sheen line, fur short strokes, silver bevel, mud with reed ticks, stone cut blocks with joints, bamboo stem with joints. Files `art/pixellab-dice/handoff_mix_framed/<die_id>_face48_mix_framed.png`; the cream-frame plates stay in `handoff_mix/`. Board `docs/art/boards/die-faces-frames.png` (cream and material, at 2× and 40 px). No PixelLab calls: its frames come back with round studs, and the 4 px frames read clearly enough by code. 9 gens of the cap 24 left unspent.

## Die face plates darkened (Dec 2026, 0 gens)
Centre luminance (mean of the central 16×16, rec. 601) below 0.37 for the pale dice (holy, apprentice, gambler, grosh, chorus, starter, tally, vigil, twinfang, frost, plus the bamboo texture): the mid and light ramp tones scaled down per die in `fam_mix.py` (`PALE`), frost's value lowered in `ink_mix.py`. Hound's fur middle calmed (stronger centre damping). All 36 plates are now between 0.11 and 0.37 at the centre. Files rebuilt in `handoff_mix/` and `handoff_mix_framed/`.
Final (the user's pick: material frames, a bit stronger): frames are now **5 px** with higher contrast (lighter lights, darker darks, the same muted ramps), and the darkened centre is cropped to 38×38 (no resampling). Only `handoff_mix_framed/` ships. Accent lines (holy gold, gambler/cinder/headsman red, tempest amber) are the inner ring of the frame. Board `docs/art/boards/die-faces-frames.png` shows the final 36 plus bamboo. 0 gens.

## The Green Descent, set 1 (Dec 2026)
24 gens: 6 plates 180×320 (pixflux, 15 forced colours, seed 201), 4 node icons 16 px (pixen), 7 foe icons 32 px (pixflux, dark palette, seed 301; jaguar and waking_finger retried at seed 311), 2 weather sprites (pixen; drip retried; spore by code), node_descent by code. Details `docs/art/descent-set-1.md`; files `art/pixellab-descent/handoff/`.

## The Green Descent: redo and the Gardener (Dec 2026)
33 of 35 gens in total (set 1 = 24). Redo: Gardener plate (seed 221) plus code fill, jaguar and howler (seed 321), finger (seeds 321, 331, both rejected; the first pillar kept). Gardener figure: `create_character` v3 text, chibi, 48 px (2 gens), template breathing-idle east (1), template walking east (1). Details `docs/art/descent-set-1.md`; files `art/pixellab-descent/handoff/`.

## Pantheon backgrounds for the Tower level-up clan choice (Dec 2026)
3 gens (cap 8): `create_image_pixflux` 180×320 (shown ×2), Apollo palette forced, lineless basic shading, medium detail, seed 401, one try each. A frontal temple at dusk with two braziers; B ruined temple half-buried in ash with broken columns and skulls on the pediment; C temple inside a cavern hall lit by a shaft of light from above. All have four fluted columns, so three bays; the bays sit in the middle third. A tiny generator mark in the bottom-right corner was painted out by code. Raw `art/pixellab-pantheon/raw_png/`, palette-reduced `final/pantheon_{A,B,C}.png` (Apollo snap). Prompts in `art/pixellab-pantheon/gen.py`. Board `docs/art/boards/pantheon-3.png`.
Chosen by the user: **pantheon C** (cavern hall with a shaft of light). Final file `art/pixellab-pantheon/final/pantheon_C.png` (180×320, Apollo snap, shown ×2). A and B stay on file. 5 of the 8 gens unspent; a variant of C with wider bays can be asked through the Manager.

## Tattoo tiles for the clan pouch card backs (Dec 2026)
8 of 12 gens: `create_image_pixen` 16 px (band, corner, cap, spine; unusable noise, drawn by code instead) and 28 px (yantra1, yantra2, seed 501; both retried at seed 511, yantra1 retry kept, cropped to 22). Prompts in `art/pixellab-tattoo/gen.py`; tiles by `tiles.py`; files `art/pixellab-tattoo/final/`; boards `docs/art/boards/tattoo-tiles.png`, `tattoo-mock-card.png`. Details `docs/art/tattoo-tiles.md`.

## Doll-theatre flats (Dec 2026)
11 of 12 gens: `create_image_pixflux`, transparent, Apollo forced, single colour black outline, seeds 601 (first pass), 611 (column_broken, plants_b, chain), 621 (plants_b). 6 PixelLab flats + the broken column by code. Prompts `art/pixellab-flats/gen.py`; files `art/pixellab-flats/final/`; details `docs/art/flats-theatre.md`.

## Rocky screen border (Dec 2026)
3 of 10 gens: three 64×64 stone textures (`create_image_pixflux`, Apollo forced, seed 701; `art/pixellab-border/gen.py`). Frame pieces built by code (`build.py`): 4 corners 40×40, 4 edges × 3 variants 64×28. Details `docs/art/border-rocky.md`; files `art/pixellab-border/final/`; boards `border-pieces.png`, `border-mock-screen.png`.
Rocky border v2 and v3 (Dec 2026): 1 more gen (a PixelLab img2img frame from a code init, seed 801, rejected), 4 of 10 in all. v2 and v3 are built by code from crops of the real Tower stone; v3 is the 9-slice kit (4 corners 52×52, edges 96×32 and 32×96) in `art/pixellab-border/final/border3_*`.
Rocky border v4 and v5 (Dec 2026): ancient-ruins versions, by code, 0 gens (still 4 of 10): `art/pixellab-border/final/border4_*` (edges 96×28, corners 52) and `border5_*` (thin: 96×20, corners 40). `docs/art/border-rocky.md`.
Rocky border: **the user picked v5 (thin ruins) with the code corners** (6 Dec 2026). Final files `art/pixellab-border/handoff_v5/border5_*` (Apollo snap), brief `docs/art/handoff-ux-border.md`, picture `docs/art/boards/border-v5-full.png`. 4 of 10 gens used, 6 unspent, closed.

## Tower Stats and Gear sheets mock art (Dec 2026)
6 gens, first tries (cap 10): 4 chip icons 16 px (pixen), a radar medallion 96 px and a hero alcove 180×320 (pixflux, Apollo forced), seed 901. `art/pixellab-sheets/`; details `docs/art/sheets-stats-gear.md`; mocks `docs/art/boards/sheets-*.png`.

## Tower pre-fight screen mock art (Dec 2026)
6 gens (cap 10): 4 icons by `create_image_pixen` (doctrine 16 px, ground 16 px, mana 16 px, versus 28 px; seeds 1001 and 1011 for the retries; ground failed twice and is drawn by code). `art/pixellab-prefight/`; `docs/art/prefight-screen.md`; mock `docs/art/boards/prefight-mock.png`.

Rocky border (all versions, v1 to v5): **not used (user, 6 Dec 2026, after an in-game try)**. Files kept under `art/pixellab-border/`. See `docs/art/border-rocky.md`.

## Tower event vignettes in the original ink style (Dec 2026)
8 of 12 gens: six 192×128 vignettes (pixflux, the originals' five colours forced), seeds 1101 and 1111 (setback and shortcut retried); setback's arrow and parley's ghost shadow fixed by code. `art/pixellab-events/handoff/`; `docs/art/event-vignettes.md`; sheet `docs/art/boards/event-vignettes-old-new.png`.
Event vignettes pick (6 Dec 2026): parley, merchant and bargain used; setback, rival and shortcut not used (the user keeps the originals). Closed at 8 of 12 gens. `docs/art/event-vignettes.md`.

## Door-step panels (Dec 2026): a proposal only, no generation
`docs/art/door-panels-proposal.md`, board `docs/art/boards/door-panels-proposal.png`.
Door strips (Dec 2026): 6 gens, 192×64 pixflux (the five ink colours forced, seeds 1201, 1211), event, rest, shrine, cache; market and elite are crops of the merchant and parley vignettes. `art/pixellab-doors/handoff_strips/`, `docs/art/door-panels-proposal.md`.
Door strips 168×32 (UX-2's banner size, Dec 2026): by code from the 192×64 strips, 0 gens (still 6 in all). `art/pixellab-doors/handoff_strips_168/`; sheet `docs/art/boards/door-strips-168.png`.

## Tower entry animation (Dec 2026): a plan only, no generation
`docs/art/tower-entry-animation-plan.md`.

## Tower entry still and door-opening frames (Dec 2026)
5 of 20 gens: the still (pixflux 180×320, 17 ink colours, seed 1301), 2 failed img2img tries (strength 150, 200: not used), and `animate_image` 8 frames on a 96×144 door crop with the open last frame drawn by code (2 gens, seed 1321). `art/pixellab-entry/handoff/`; `docs/art/tower-entry-animation-plan.md`; boards `entry-frames.png`, `entry-door-open.gif`.

## Tower loot chests (Dec 2026)
7 of 12 gens: 3 closed chests (pixflux 64×48, the 17 ink colours, seed 1401), 3 open (seed 1421), 1 failed img2img. `art/pixellab-chests/handoff/`; `docs/art/loot-chests.md`; sheet `docs/art/boards/loot-chests.png`.
Loot chests: **not used (user, 8 Dec 2026)**: no chests, the pouch and cards stay; the files stay in `art/pixellab-chests/`; closed at 7 of 12 gens.

## Voidkin and orc, less chibi: a test (Dec 2026)
6 gens: route A (standard, heroic, 2 gens, not recommended) and route B (v3 text, adult prompt, 4 gens, recommended). `art/pixellab-hero-adult/`; `docs/art/hero-adult-test.md`; board `docs/art/boards/hero-adult-test.png`.
Voidkin and orc, second test (keep the current style): 4 gens (img2img from the current warriors); orc beefier south good, orc east failed, voidkin no-horns south good, voidkin east not made. `docs/art/hero-adult-test.md`, board `docs/art/boards/hero-adult-test2.png`.
Voidkin and orc, third test: 4 gens, the orc (head on the dwarf's body by code, then 1 PixelLab img2img) and the voidkin (short hair by PixelLab, black skin by code). `docs/art/boards/hero-adult-test3.png`.
Voidkin and orc, fourth test: 2 of 4 gens: orc (trimmed composite then PixelLab img2img, the original head pasted back by code) and voidkin (black skin, white eyes, redrawn by PixelLab). `docs/art/boards/hero-adult-test4.png`.
Voidkin and orc, fifth test: 1 of 2 gens: orc bulkier by code (the original widened), voidkin simple clothes by PixelLab with white eyes by code. `docs/art/boards/hero-adult-test5.png`.
Dwarf rogue review (0 gens): the east view, the idle east and the walk strips are faceless and without the dagger; plan: the west view mirrored for the east, the strips patched by code or redone (about 3 gens). `docs/art/dwarf-rogue-review.md`.

## Voidkin adult set (all five callings, user approved)
Warrior, mage, rogue, cleric, ranger. 48 px, 8 directions plus idle and walk east strips (west mirrored). Black skin, white eyes by code colour remap on the img2img dress of the warrior south. Cost: warrior as logged in hero-adult-test.md; four other callings 20 gens (8 dress, 4 characters, 8 animations). Staged in `art/handoff/voidkin-adult/` (brief inside), handed to UX-2. Board: `boards/hero-adult-voidkin-callings.png`.

## Hero doll orc: basic_orc as is (user: "Use basic_orc as core orc character, no change")
`Basic_Orc` (state #13 of the Hero group, id f2222363-dac1-467b-a40e-6754f2b1b21a, 48x48, 8 directions, no animation of its own): a bald green orc in a dark cloak with a sword on the back. Not the same as orc_starter (#4, dark hair, cream tunic). Exported at `art/pixellab-npc-export/13_hero_basic_orc/`. Board `boards/basic-orc-as-is.png`. 0 gens.

## Orc warrior (basic_orc, unchanged) and dwarf rogue v3 (from dwarf mage try 3): 8 directions, idle, walk
Orc: Basic_Orc id f2222363-dac1-467b-a40e-6754f2b1b21a, animations idle (4) and walk (6) east added, west mirrored: 2 gens. Dwarf rogue: v3 character from the try-3 south (`raw11/s_2`), id 2e215846-2192-4816-87d3-3ffe290c76e3, 1 gen, idle and walk 2 gens. Files `art/pixellab-hero-adult/orc_warrior_basic/` and `dwarf_rogue_v3/` (hard alpha only), board `boards/orc-basic-and-dwarf-rogue-v3.png`, GIFs `boards/{orc_warrior_basic,dwarf_rogue_v3}-{idle,walk}_east.gif`. Total 5 gens. Not handed to UX.

Update (8 Dec): the dwarf rogue v3 above is **not used (user, 8 Dec)**; the dwarf rogue stays as it is in the game. The orc warrior from basic_orc goes on.

## Orc warrior (basic_orc): walk fixed by code, hand-off staged
The PixelLab walk dropped the cloak and drew the sword in front; re-running the template returned the same (already complete, 0 gens). Walk rebuilt by code from the east view plus the walk's feet rows and a 1 px bob. GIF `boards/orc_warrior_basic-walk_east.gif`. Staged in `art/handoff/orc-warrior-basic/` (brief inside). Dwarf rogue v3: not used (user, 8 Dec).

## Bonfire for the Tower floor scene (Manager, 8 Dec)
Still: pixflux 64x64 in the hero palette (the Tower's 17-colour ink set has no orange, so fire colours come from the hero palette), seed 5, 1 gen. Loop: animate_image 8 frames, 1 gen (`art/pixellab-bonfire/gen.py`). Files `art/pixellab-bonfire/final/bonfire_still.png`, `bonfire_loop.png` (8 frames, 512x64). Note: after frame 1 the flame is smaller than the still. GIFs `boards/bonfire-loop.gif`, `boards/bonfire-with-hero.gif`. 2 gens. Not handed to UX.

## Seated hero test (orc warrior, Manager 8 Dec), 1 gen
animate_image 64x64 frame, 8 frames, "sits down, legs crossed, facing right" from the orc warrior east (`art/pixellab-bonfire/raw/seat_0/`): the hero sits down in 4 frames and holds a seated pose in the last 4. Board `boards/seated-test-orc.{png,gif}`. Full set: 25 heroes (5 peoples x 5 callings), 1 gen each = 25 gens, idle by code (1 px bob).

## Seated orcs (user: "Go for orc"), 4 gens (warrior was the test): all 5 orc callings sit down well
animate_image from each east doll, 64x64, 8 frames, same prompt. Staged in `art/handoff/orc-seated/` (brief inside), previews `boards/seated-orc-<calling>.gif`. Seated gens so far 5 (test + 4); 20 heroes remain (humans, elves, dwarves, voidkin).

## Seated heroes, all 25 (Manager: seat all, cap 30)
Same animate_image recipe (64x64, 8 frames, seed 4) from each east doll: 5 orc + 20 others = 25, + 1 retry (voidkin ranger, seed 9) = 26 gens. Staged in `art/handoff/hero-seated/` (brief inside), board `boards/seated-all-25.{png,gif}`.

## Painted skill effects: step 1 plan and step 2 test (8 Dec)
Plan `docs/art/skill-effects-plan.md` (143 hero skills + 17 spells, tiers, one-line concepts; 0 gens). Test of 3 effects on the fight stage, 9 gens: basic slash (crescent still, 2 tries, + 1 anim), fireball (still + anim 8 frames), titan's foot (2 stills + a first/last interpolation of 2 gens that morphed the foot into a stump, so not used: the foot is code motion over the still, with code dust). Board `boards/skillfx-test.png`, GIFs `boards/skillfx-test-{basic_strike,fireball,titan_foot}.gif`, raw in `art/pixellab-skillfx/raw/`. Nothing to UX.

## Painted skill effects, batch 1: showpieces (Manager: user chose B, cap 130 gens in total)
12 painted 96x96 sequences (still pixflux, Apollo palette forced, lineless, 1 gen each; animate_image 8 frames at 96x96 = **2 gens each**, not 1): dust, burst, sigil (Dominion lantern seal), hand (blood-ink, the Open Hand), roots, meteor, void, lightning, arrows, blade, flame (First Lantern), frost. 15 stills (3 retries: hand, roots, arrows) + 12 anims x 2 = **39 gens**. With the 9-gen test: **48 of 130**. Staged strips `art/pixellab-skillfx/final/b1/fx_<name>.png` (864x96, 9 frames, hard alpha); stage compositions (code motion: giant foot falling and landing on the foe, ruined-foot shadow, sigil on the hero then burst, fireball with the painted burst, a shake and flash) as GIFs `boards/skillfx-b1-<name>.gif`, board `boards/skillfx-b1.png`. Concepts follow Narrative's lore fixes. Nothing to UX.

Batch 1 redo of the weak three (Manager, user's note): roots (green living Gardener roots: still 1 + anim 2), arrows (a large falling volley: still 1, landing by code), ruined stone foot (a real foot with toes: still 1, shadow strike by code), the giant's foot gets a code-drawn cut sign. **5 gens** (the 3 stills first tried: hand, roots and arrows retries were already counted). Total so far **53 of 130**. Board `boards/skillfx-b1-redo.png`; GIFs `boards/skillfx-b1-{roots,arrows,ruined_foot,giant_foot}.gif`; files `art/pixellab-skillfx/final/b1/`.

## Painted skill effects, batch 2: style families at 64x64 (cap 130)
15 families: still pixflux 64x64 (Apollo palette forced, lineless, 1 gen) + animate_image 8 frames (1 gen): heavy_slash, impact, pierce, bolt, flame, heal, radiance, holy_fire, shield, stone_shield, shout, shadow, smoke, drain. The `slash` family reuses the basic crescent from the test (two tries with a sword prompt gave swords). 15 stills + 2 retries (slash, heavy_slash) + 14 anims = **31 gens**; total **84 of 130**. Strips `art/pixellab-skillfx/final/b2/fx_<family>.png` (576x64, 9 frames, hard alpha), board `boards/skillfx-b2.png`, GIFs `boards/skillfx-b2-<family>.gif`. Re-tint by element in code. Nothing to UX.

## Painted skill effects, batch 3: the last 8 families at 64x64
wind, whirl, splash, mana, poison, claw, quake, volley: 8 stills + 1 retry (quake) + 8 anims = **17 gens**; total **101 of 130**. Board `boards/skillfx-b3.png`, GIFs `boards/skillfx-b3-<family>.gif`, strips `art/pixellab-skillfx/final/b2/fx_<family>.png`. Hand-off staged (HELD): `art/handoff/skillfx/` (BRIEF.md, `skill_map.json` for 160 skills and spells, `strips/`).

Update (8 Dec, user: "Attack bonfire is weird, remove it"): the batch-2 `flame` and `holy_fire` families are **not used**; strips removed from the hand-off; flame skills map to `fireball_burst`, holy-fire skills to `radiance` with a warm fire tint. 0 gens.

Update (8 Dec, user): `first_lantern_flame` is **not used (user, 8 Dec)**; cleric_second_dawn and wrath_of_dawn use `radiance` with the fire_warm tint. 0 gens; the set stays closed at 101.

## N3b: new skill icons for the basic attack and the shield (Manager, user's notes on v2.10.264), 4 gens
create_image_pixen 16x16, 2 seeds each (strike: a plain steel sword; guard: a round wooden shield with a steel rim), Apollo-snapped, hard alpha. Chosen: seed 1 of each (`art/pixellab-basicicons/final/basic_strike.png`, `basic_guard.png`, 16x16); the others stay in `raw/`. Board `boards/basic-icons-n3b.png` (today's improvised_strike and brace beside the new ones). They are object icons without a rarity frame; a diamond or shield frame can be added by code if UX wants it. Not handed to UX yet. Counted separately from the 101 of the skill-effects envelope.

## N2: head-animated idle, test on the voidkin rogue, 1 gen
animate_image on a 64x64 padded frame (hero at x 8, y 12), 8 frames, "idle: breathing, the head tilts and turns a little": `art/pixellab-headidle/raw/voidkin_rogue_0/f0-f8.png`. GIF beside the current idle: `boards/head-idle-test-voidkin-rogue.gif`, frames `boards/head-idle-test-frames.png`. Not handed to UX.

## N2 batch: head-animated idle for all 25 heroes (Manager: user approved, cap 32 gens)
animate_image on a 64x64 padded frame (hero at x 8, y 12), 8 frames, gentler prompt ("nods a pixel, tilts a few degrees, always facing right"). Gens: 2 on the voidkin rogue (test + gentler retry) + 24 others + 5 retries (elf warrior, dwarf cleric, voidkin cleric, orc mage, human warrior, seed 7) = **31 of 32**. Post (`art/pixellab-headidle/post.py`): hard alpha, detached specks removed, anything more than 3 px outside the frame-0 silhouette cleared, crop to 48x48. Strips `art/pixellab-headidle/final/<people>_<calling>_idle_head_east.png` (9 frames of 48x48 = 432x48; west is a mirror). Board `boards/head-idle-all-25.png` (frames 0, 2, 4, 6), GIF `boards/head-idle-all-25.gif` (all 25 animating). A few small white specks remain above the head on elf warrior, dwarf cleric, voidkin warrior and cleric, orc mage. Not handed to UX.

## Tower Dice tab: stone alcove and 3 object options (Manager, user's notes), 4 gens
pixflux in the Tower's 17-colour ink palette (`test/qa_tower_ink_palette_test.dart`; hard alpha, snapped): the alcove 96x128 (an arched niche in dark stone, transparent outside), and three objects 64x48: a round pedestal, a low altar with red wax runes, an iron brazier with an ember (not a bonfire). Files `art/pixellab-alcove/final/alcove.png`, `alcove_{pedestal,altar,brazier}.png`; board `boards/alcove-dice.png` (each object under a placeholder die). 4 gens, one try each. Not handed to UX.

Head idle closed at 31 gens (user approved all 25). Specks on elf warrior, dwarf cleric, voidkin warrior and cleric, orc mage cleaned by code (0 gens; the orc mage arm kept). Staged in `art/handoff/head-idle/` with a BRIEF, handed to UX-2.

## Dice tab alcove and pedestal in ink style (user: "Make it ink style"), 3 more gens
The user picked the pedestal (altar and brazier **not used (user, 8 Dec)**; the first alcove closed at 4 gens). Ink redraw: pixflux "ink drawing, bold black outline, flat fills, three tones" for the alcove and the pedestal (+1 pedestal retry that returned the same style): 3 gens, 7 in all. The PixelLab ink version's black outlines vanish on the dark Tower background and the fills carry noise, so I also made a **flat ink version by code** (0 gens): bold ink outline, two stone tones and a highlight, joints in ink, the arch in radial blocks. Files `art/pixellab-alcove/final/alcove_ink_code.png` (96x128) and `alcove_pedestal_ink_code.png` (48x34); the PixelLab ink ones are `alcove_ink.png` / `alcove_pedestal_ink.png` (dimmed to the Tower greys) and `*_bright.png`. Board `boards/alcove-ink.png` (current | PixelLab ink | flat ink by code). Not handed to UX.

## Dice tab alcove and pedestal matched to the Tower art (user: "like the design system and the other art"), 0 gens
Drawn by code from the existing pieces: the arch and walls take the brick texture, tones and edge light of `assets/visuals/tower_ink/fight_band*_scene.png` (blocks in 394A50 and 577277 with 151D28 joints, light on top-left edges, an INK outline, a darker brick back wall with a soft light), and the pedestal takes the black-violet ink slab of the Tower event vignettes (28283A with 090A14 joints, a paper rim light) with a small red cloth (A53030, 752438) like the Tower banners. Tower 17-colour palette only. Files `art/pixellab-alcove/final/alcove_matched.png` (96x128) and `alcove_pedestal_matched.png` (52x34); the earlier tries stay on file, not used. Board `boards/alcove-ink-match.png` (first version | matched | an existing Tower fight scene | an existing event vignette). Not handed to UX.

Alcove decision (user, 8 Dec): the FIRST pixel-stone alcove and round pedestal are the ones used (`art/pixellab-alcove/final/alcove.png`, `alcove_pedestal.png`). The ink, PixelLab-ink, flat-ink and matched variants are **not used (user, 8 Dec)**; the altar and brazier too. Closed at 7 gens. Handed to UX-2.

## Ink tabs: the 17 pieces for Stats, Gear and Dice (UX-2's list; cap 22 gens), 14 gens
pixflux in the Tower palette (edge, tag, seal, radar disc, slot, plinth, face row: 7 gens; the 20x20 badge was too small for pixflux, 1 pixen gen) + 6 pixen 24x24 silhouettes = 14 gens. Kept from PixelLab: seal, radar disc, plinth, face row, the 6 silhouettes (flattened to two greys). By code (0 gens): the panel edge (the generated strip was a thin brick course), the two tab tags (the generated tag was a tiny pendant), the slot (the seal's ring with a dark centre), the red seal and red slot ring, the value badge (the generated one was noise). Files `art/pixellab-inktabs/final/` (17), staged `art/handoff/ink-tabs/` with a BRIEF (held). Board `boards/ink-tabs-pieces.png`, `ink-tabs-gear-mock.png`. 14 of 22 gens.

Ink tabs redo (user, 8 Dec): the radar disc is now a parchment wash (a pixflux 160x160 parchment prompt gave a clean ragged disc, then recoloured and stained by code in the paper pair E7E1CD / C9C2A6) and the plinth a plain chamfered stone slab drawn by code (the PixelLab plinth tries were still bricks). 2 gens; total **16 of 22**. Hand-off released to UX-2 with the BRIEF. Board `boards/ink-tabs-pieces.png`.

## Weather pop-in vignettes, 7 pictures (Manager, user; cap 10 gens), 9 gens
pixflux 192x128 with the event vignettes' recipe (`art/pixellab-weather/vignette_gen.py`, cut-paper prompt, five colours forced, seed 1201): rain, storm, fog, dust, sandstorm, ash, snow; retries for dust and sandstorm (seed 1202; kept the first dust and the second sandstorm). Board `boards/weather-vignettes.png`; staged `art/handoff/weather-vignettes/` with a BRIEF. 9 of 10 gens. (The existing `art/pixellab-weather/gen.py` and `jobs.json` are the earlier weather-particle work and are untouched.)

## The Tower merchant shopkeeper, 2 poses (Manager, user picked layout C; cap 4 gens), 3 gens
create_character v3 from text, chibi, 48 px, 8 directions (id 2f1dbb68-b5e5-4ad3-9e41-7e61d246ab14, 2 gens): a stout bearded man, wide-brimmed hat, backpack with blankets, purse. Standing = the east or south-east view; seated = animate_image 64x64 8 frames sit-down from the east view (1 gen). Hero palette, hard alpha. Board `boards/merchant.png`, `boards/merchant-seated.gif`; staged `art/handoff/merchant/` with a BRIEF (held until the board is seen). 3 of 4 gens.

Merchant redo (user: "darker and more mysterious, hooded or cloaked, no cowboy hat"), the last gen of the 4 cap: img2img from the first merchant's south view (`art/pixellab-merchant/redo.py`, seed 21, strength 110, hero palette): a deep dark hood, a long dark cloak, the same pack. South view only: `art/pixellab-merchant/redo/south_try1.png`. Board `boards/merchant-compare.png`. The 8 directions (v3 from this reference, ~1 gen) and the seated pose (~1 gen) would be 2 gens over the cap; asked the Manager. The first merchant stays staged in `art/handoff/merchant/` until the user picks.

Hooded trader finished (user: "Keep both"): v3 from the new south view as a reference (1.0 gen, id cf1e4acf-fcca-4cf5-86d7-48e2619b0c2c) + sit-down from the east view (1 gen). The merchant job total is 6 gens (first merchant 3 + hooded 3). Staged in `art/handoff/merchant-hooded/` with a BRIEF (the first merchant is in `art/handoff/merchant/`). Board `boards/merchant-hooded.png`, GIF `boards/merchant-hooded-seated.gif`.

Foe skill effects (user: "reuse + paint the bosses"): the 23 foe-only skills mapped to the existing painted effects at 0 gens: `art/handoff/skillfx/foe_skill_map.json` and `FOE_SKILLS.md`. The boss showpieces (3 to 5, cap 10 gens) wait for the user's go.

## Hooded Stranger's ware pictures (UX-2 via Manager; the user's "go" 9 Dec), 6 gens of 8
pixflux 32x32, Apollo forced (`art/pixellab-ware/gen.py`): rare (rule card, gold edge), sealed (wax-sealed bundle), charm (retry: first try a mushroom on a stick), map (red X), blood (drop on a coin). Staged `art/handoff/ware/` with a BRIEF; board `boards/ware-icons.png`.

## Tower market floor plate (user's "go" 9 Dec; cap 4), 2 gens
pixen 180x320 with the peaceful-plates recipe (`art/pixellab-market/gen.py`): the first try (seed 11) had a partial awning and a stair on the floor, the second (seed 12, empty floor band stressed) is the plate, snapped to Apollo. Staged `art/handoff/market-floor/` with a BRIEF; board `boards/market-floor.png`.

## Foe family banners, stills (user: "keep classic shape, generate with pixel art and add animation"; option A, cap 36 gens)
10 stills 64x96, pixflux, Apollo forced, hard alpha (`art/pixellab-banners/gen.py`; stills `art/pixellab-banners/stills/banner_<family>.png`): beast, undead, outlaw (flag), warden, cultist (flag), construct, giant, void, angel, demon. 10 first tries + 4 retries (warden, construct, giant, demon) = **14 gens**. Board `boards/foe-banner-stills.png`. Animations (8 frames, 2 gens each = 20) wait for the Manager to confirm the stills.

## Foe boss showpieces (user: "reuse + paint the bosses"; cap 10), 9 gens
archon_eclipse (a black disc, gold corona flare), matriarch_brood_call (a swarm of rats), warden_bone_storm (a whirl of bones): pixflux 96x96 stills (3) + animate_image 8 frames at 2 gens each (6). The eclipse animates well; the rat swarm and the bone whirl barely moved in PixelLab, so their motion (rush-in with jitter; spin with a pulse) is done by code over the painted stills. The Sovereign and the Inquisition keep existing effects (void, sigil_strike). Strips in `art/handoff/skillfx/strips/` (fx_eclipse, fx_brood, fx_bonestorm); board `boards/skillfx-boss.png`, GIFs `boards/skillfx-boss-*.gif`. Foe skill map updated. 9 of 10 gens.

## Pouch card tear, 6 frames (user's "go" 9 Dec; cap 6), 1 gen
pixflux 32x256 painted a ragged vertical crack (`art/pixellab-pouchtear/gen.py`, seed 7: a dark jagged gap shape); the six 300x520 frames are assembled by code from UX-2's blank card (`art/pixellab-pouchtear/assemble.py`): the crack path from the painted tear, the cut with paper fibres and an edge shadow, the halves pulling apart, twisting and falling. Staged `art/handoff/pouch-tear/` with a BRIEF; board `boards/pouch-tear-frames.png`, `boards/pouch-tear.gif`.

## Foe idle pilot: the plague hound (user's "go" 9 Dec; cap 4), 1 gen
animate_image on the current `assets/visuals/fighters/plague_hound_idle_west.png` (60x60 padded to 64x64), 8 frames, a breathing idle with head dip and ear and tail twitch; Apollo-snapped, hard alpha, cropped back to 60x60. `art/handoff/hound-idle/` with a BRIEF; `boards/hound-idle.gif`, `hound-idle.png`. 1 of 4 gens.

Hound idle fixed (UX-2: the Apollo snap shifted the colours browner than the grey plague_hound): the 9 frames re-snapped to the live sprite's own palette, frame 0 the live sprite, by code (0 gens): `art/handoff/hound-idle/plague_hound_idle_painted_west_fixed.png`; board `boards/hound-idle-fixed.png`, `.gif`. Still 1 of 4 gens.

Foe banner pilot (Manager, the user wants to see one first): the outlaw red flag animated with animate_image 8 frames at 64x96 = **1 gen** (not 2: the 64x96 size costs 1), a gentle cloth ripple, the pole still. `art/pixellab-banners/anim/banner_outlaw_anim.png` (9 frames of 64x96), GIF `boards/banner-outlaw-pilot.gif` (still | animated). The other 9 animations would be 1 gen each (9), so the banners come to 14 + 1 + 9 = 24 of the 36 cap. Banner gens so far: 15.

Foe banner signs (the user: "the banners do not have the family sign"): PixelLab inpaint_image costs 10 to 15 gens a picture, so the signs are drawn by code onto the stills (0 gens) and carried by the animation (1 gen each). Two pilots: beast (three claw slashes) and outlaw (crossed daggers): `art/pixellab-banners/stills/banner_beast_sign.png`, `banner_outlaw_sign.png`; board `boards/banner-signs-beast-outlaw.png`. Banner gens so far 15 of 36.

Foe banners, the 10 animated (user: the sign is the foe's shadow, UX overlays it; keep the stills plain): animate_image 64x96 8 frames, 1 gen each (outlaw was the pilot; 9 more); each family's frames re-snapped to the colours of its own still (no flicker). `art/handoff/banners/` with a BRIEF; boards `boards/foe-banners-animated.png`, `.gif`. Banner total **24 of 36**; the code-drawn beast and outlaw signs are not used. All gens in the user's "go": 6 ware + 2 plate + 1 pouch tear + 24 banners + 9 boss + 1 hound = 43 of 68.

## Market shop wood frame (user: "Use PixelLab for the wood frame"; the user's "go" 10 Dec), 2 gens
pixflux in the Apollo palette (`art/pixellab-shopwood/gen.py`): the awning strip (64x32) and a planks sheet (96x96: post, sign board, counter); cut and arranged by code into `art/handoff/shop-wood/` (awning 36x22 tile, sign 50x49 9-slice, post 14x24 tile, counter 24x14 tile from the post's wood turned sideways with nails drawn, corner caps). Board `boards/shop-wood-frame.png`, `shop-wood-pieces.png`. 2 of 4 gens.

## Pre-fight option A pieces (UX-2's exact list; the user's "go" 10 Dec; with the wood frame cap 20), 11 gens
pixflux button and plaque tries (a round disc and a filled square: not used), 9 pixen 32x32 icon paintings (white masks). Final: the button, pressed button and plaque are drawn by code to UX-2's exact spec; of the icons, skull, spark and cloud come from the PixelLab paintings (max-pooled to 16 px), the other six are code-drawn 16 px masks. `art/handoff/prefight/` with a BRIEF; boards `boards/prefight-pieces.png`, `prefight-icons.png`. Wood 2 + pre-fight 11 = 13 of 20.

## Showpiece attacks (user: "Make them with pixel lab, and the hand should handle the striking sword"; "go" 10 Dec; cap 32), 28 gens
10 stills (96x96 or 64x64, pixflux, Apollo) + 2 retries (the sword hand and the ground crack; the crack was then drawn by code) + animate_image: 7 at 96x96 (2 gens), 2 at 64x64 (1 gen). Motion by code for the skeleton arm, the serpent body, the scythe and the crack. `art/handoff/showpieces/` (+ left mirrors), `art/pixellab-showpieces/`; board `boards/showpieces.png`, GIFs `boards/showpiece-fx_*.gif`. Batches so far: wood 2 + pre-fight 11 + showpieces 28 = 41.

## Hero-buff auras, 10 strips (UX-2's list; "go" 10 Dec; cap 24), 19 gens
6 stills (pixflux 96x96, Apollo) + 3 retries (stone, radiance, shout) + 5 animations at 2 gens; shouts drawn by code (the retry still drew a little figure); the pairs split by code; posterised to 4 tones; the shield dome dithered see-through. `art/handoff/auras/` with a BRIEF; `art/pixellab-auras/`; boards `boards/auras.png`, `aura-*.gif`. All three batches: wood 2 + pre-fight 11 + showpieces 28 + auras 19 = 60 gens.

## Die-face sample, 4 styles painted large (user: "Go sample"; the user finds UX-2's code-drawn faces bad), 5 gens of 6
pixflux 128x128, Apollo forced (`art/pixellab-diefaces/gen.py`), one tile per style: A inked parchment (first try had a stray magenta star: retried), B carved Tower stone, C dark lacquered wood with brass corners, D engraved bone. Neutral edges. Cropped to the tile and reduced by code to 64, 48 and 32 with a palette re-snap to the tile's own 24 main colours: `art/handoff/die-face-sample/face_<A-D>_<128|64|48|32>.png` (held, not handed). Board `boards/die-face-sample.png` (large + each size, and with a skill glyph).

## Pennant and element overlays (13 Dec)
Pennant 180x32 strip (pixflux still, animate_image 8 frames, flame band tiled by code, caps from frame 0): 2 gens. Element overlays fire/shock/frost 128x64: fire still + animation (the still's tan centre removed by code), shock still x3 (frame, then single bolt; bolt animation placed twice by code), frost still x1 (+1 blank, free) + animation: 8 gens. Hand-off `art/handoff/pennant/`, `art/handoff/elements/`; raw `art/pixellab-pennant/`, `art/pixellab-elements/`. Boards in `docs/art/boards/`.

## Die faces, full set (13 Dec)
Styles A, B, D, faces 2..6 each: pixflux 128x128, Apollo forced, img2img from the style's sample tile (init strength 220 for face 2, 150 for 3..6), different wear in each prompt; 15 gens. Reduced to 128/64/48/32 by code. `art/handoff/die-faces/`, boards `docs/art/boards/die-faces-*.png`. Raw in `art/pixellab-diefaces/raw/`.

## Heal aura redraw and tier A foe stills (13 Dec)
Heal: one pixflux try (floor ellipse only, 1 gen), so the strip is drawn by code (`art/pixellab-heal/assemble.py`). Tier A: 5 foes, img2img from live sprites (pixflux 48x48 / 60x60, init strength 60 to 120), 1 failed character try (standard oblique, floating figure, 1 gen). 11 gens in all. `art/handoff/foes-tier-a/`, raw `art/pixellab-foes-a/`.

## Skill-icon sample, 6 icons (13 Dec)
pixflux 32x32 Apollo glyphs, reduced by code into today's container: 9 gens (6 + 3 re-draws). `art/handoff/skill-icons-sample/`, raw `art/pixellab-skillicons/`, board `docs/art/boards/skill-icons-sample.png`.

## Drawer elements, batch 1 (17 Dec, go relayed by the Manager, #1656 merged)
pixflux 32x32 Apollo: spark orb 1, brimming hand 1, open vein 3, two hands 3 (second and third tries), ice crust pixen 24x24 x2 = 10 gens. Reduced by code (icons into the skill-icon diamond, 9 px glyph). `art/handoff/drawer-elements/`, raw `art/pixellab-drawer/`, board `docs/art/boards/drawer-elements.png`.

## Tower backgrounds test batch (17 Dec, go relayed by the Manager)
pixflux 180x320 Apollo forced: corridor x3, shaft x3; transparent props: 3 stairs x2, pipes x2, windows x2, bedrolls, cairn = 18 gens. `art/handoff/tower-bg-test/`, raw `art/pixellab-towerbg/`, boards `docs/art/boards/tower-bg-test.png`, `tower-bg-candidates.png`.

## Rime passive icons (17 Dec, go relayed by the Manager)
pixflux 32x32 Apollo, thick-silhouette prompts: 4 tries + 3 re-draws = 7 gens; reduced to 16x16 (14 px glyph) and an exact 2x 32x32. `art/handoff/rime-passives/`, raw `art/pixellab-rime/`, board `docs/art/boards/rime-passives.png`.

## Open Shaft retry (17 Dec, cap 6, 5 gens)
pixflux 180x320: shaft2 x3 (a huge stair in the plate itself, lit windows), a bigger stair prop 128x128 x2. Picks: `bg_shaft2_stair.png` (endless flight to a bright opening), `bg_shaft2_helix.png` (a double-helix stair), `bg_shaft2_landing.png` (huge flight, wide landing, lit windows), `stair_big.png`. Board `docs/art/boards/tower-shaft-retry.png`. Script `art/pixellab-towerbg/gen.py` (keys shaft2, bigstair), composite `compose.py`.

## Rime redraw (17 Dec, cap 4, 4 gens)
Rime Bite and Absolute Zero redrawn bolder (pixflux 32x32, 2 tries each): `rime_bite` is now a bold frosted tooth, `absolute_zero` a thick six-armed snowflake without the circle. Old files kept as `*_v1.png`. Board `docs/art/boards/rime-passives-v2.png`.

## Tower new style test, BLAME!-mood in medieval stone (17 Dec, cap 20, 12 gens)
closed_cell x2, closed_vault x2, huge_up x2, huge_down x2, huge_side x2, corridor_m, shaft_m; the full Tower set (cap 75) was withdrawn by the user's new direction (0 gens spent on it). `art/handoff/tower-style-test/`, raw `art/pixellab-towerbg/raw/`, boards `docs/art/boards/tower-style-*.png`.

## Full Tower set (17 Dec, user's go relayed, hard cap 75), progress
Wave 1 (10 gens): c1 r2 h1 h3 s2 v1 r8 h5 c4 x2. Board `docs/art/boards/tower-full-1.png`. Files `art/handoff/tower-full/plate_<key>.png` (180x320, blue stone and lanterns as in the style test), raw `art/pixellab-towerfull/raw/`, script `art/pixellab-towerfull/gen.py` (key list inside).

Full Tower set, final (17 Dec): 52 plates + 14 props = 66 first tries, 7 retries (s2 s1 h5 r8 s4 s7 r1) = 73 of cap 75. Hand-off `art/handoff/tower-full/`.

## Boss animations (17 Dec): claimant_morrow west 4 + south 4 (earlier), then legate and sovereign 4, 17 wardens idle 17 + attack 17, 8 attack retries, 1 claimant blade retry = 47 of the cap 65 for the relayed batch. `art/handoff/boss-anim/`, raw `art/pixellab-bossanim/`.

## Decision of 18 December 2026 (relayed by the Manager)
The ink style stays the Tower's main style. The warden and boss floors keep their ink pictures; the special-floor plates `x1`, `x2` and `x3` of the full set are not used (`art/handoff/tower-full/plate_x1..x3.png` stay in the folder, unwired). No generation needed.

## Starter icons for three callings (18 Dec, go relayed, cap 27, 14 gens)
Rogue (Quick Hands, Twist the Knife, Low Blow), Cleric (Ember Ward, Bank the Coals, Sanctuary), Ranger (Steady Breath, Hobble, Patience): 32x32 Apollo glyphs reduced to 16x16 and an exact 2x 32. `art/handoff/starter-icons/`, raw `art/pixellab-starter/`, board `docs/art/boards/starter-icons.png`.

Twist the Knife redraw (18 Dec, user's request): 3 PixelLab dagger tries (`twist_a/b/c`), the third reduced, the twist ring drawn by code. Starter icons total 17 of the cap 27.

Low Blow and Hobble redraw (18 Dec, go relayed): `lb_a` (boot kick) and `hb_a` (arrow through a boot) picked from 4 tries (4 gens); starter icons total 21 of the cap 27.

## Merchant walk cycles (20 Dec, Manager's go, cap 6, 2 gens)
animate_character pixminimax east, 8 frames, on the bearded merchant (2f1dbb68-...) and the hooded one (cf1e4acf-...): 1 gen each; 6 frames picked, snapped to the keeper's palette, 288x48 sheets. `art/handoff/merchant-walk/`, raw `art/pixellab-merchantwalk/raw/`, board `docs/art/boards/merchant-walk.png`.

## Merchant redesign, concept (20 Dec, user: mysterious, cape, very old dark banner, black and neon green; cap 16, 4 gens so far)
Keeper: pixflux 48x48 img2img from the hooded keeper's east doll (strengths 90, 50, 70; the 70 try kept: black void face under a deep hood, backpack under a long dark cape, green stitched marks); banner: pixflux 64x96, black cloth, neon-green emblem and edge lines, tattered hem (1 try). Board `docs/art/boards/merchant-concept.png`; concept files `art/handoff/merchant-new/`; raw `art/pixellab-merchant2/raw/`. Not wired; sheets wait for the user's pick.

Merchant concept v2 (20 Dec, user: the banner is held by the NPC, the fight flag stays): the keeper (try 3) with the pink chin pixels removed and two neon-green eyes, holding a pole with a crossbar and the black / neon-green banner scaled to 28x44, composed by code (0 new gens; total stays 4 of 16). `art/handoff/merchant-new/concept_keeper_with_banner_64x84.png`, board `docs/art/boards/merchant-holding-banner.png`.

Merchant caped keeper sheets (21 Dec, Manager's go ~4 gens): animate_image on the whole figure with the banner (2 gens, dropped: the emblem flipped), then the keeper alone idle + walk (2 gens); pole and banner added by code with a sway; sheets 6 frames of 64x84. Total 8 of the cap 16. `art/handoff/merchant-new/`.

## Three rare Tower merchants, concept (21 Dec, Manager's go, cap 20; 9 gens so far)
Per Narrative's final brief (docs/proposals/tower-rare-merchants.md): the Die-Filer (amber, a die cut in half), the Pawnbroker of the Stair (violet, a key whose bit is a door), the Scribe in the Margin (vermilion, a quill crossing an open eye). Keepers: pixflux img2img from the Stranger's clean keeper (3 + 2 retries); banners 64x96 (3 + 1 retry; the die's split by code). Composed with pole by code. Board `docs/art/boards/rare-merchants-concept.png`; `art/handoff/merchant-rare/`; raw `art/pixellab-rare/raw/`.

Rare merchants, the user's three (21 Dec): the Die-Filer and the Pawnbroker were dropped by the user after 5 gens (die keeper 1, die banner 2, pawn keeper 1, pawn banner 1); the Scribe 4 (keeper 3, banner 1), the Knot-Mender 2 and the Reliquarist 2 (keeper and banner 1 each) = 13 of the cap 20. Board `docs/art/boards/rare-merchants-concept-final3.png`, files `art/handoff/merchant-rare/concept_{scribe,knot,reli}_64x84.png`.

Rare merchants concept v2 (21 Dec, cap raised to 26): Scribe sleeves reddened by code on the PixelLab figure (2 tries first, 70 strength try kept for the grey robe), Reliquarist redrawn tall from the pawnbroker silhouette (2 tries, 1 kept), Knot-Mender banner redrawn as a die on madder red (1). 18 of 26 gens in all.

Rare merchants sheets (21 Dec, go relayed): keepers animated alone (animate_image, 6 gens: idle + walk for scribe, knot, reli), pole moved off the figures and banner sway by code, 8-bit PNGs 384x84. Total for the batch 24 of the cap 26. `art/handoff/merchant-rare/`, board `docs/art/boards/rare-merchants-sheets.png`.

Tower store ware icons (21 Dec, Manager's go, cap 8, 7 gens): skill_fuse, skill_rank, skill_fresh, dice_cut, relic_light, pixflux 32x32 Apollo forced; fresh's strike-through by code. `art/handoff/ware-store/`, board `docs/art/boards/ware-store-icons.png`.

Tower card backgrounds (21 Dec, Manager, cap 16): skill, gear, potion, die, spell, purse pixflux 96x64 Apollo forced (gear and potion redrawn once) + skill_upgrade (parchment with a code-drawn ^ chevron) = 8 gens. Toned and cleaned by code. `art/handoff/card-backgrounds/`, board `docs/art/boards/card-backgrounds.png`. Concepts, not handed to UX until the user OKs.

Tower card backgrounds redo in the ink family (21 Dec, user: PixelLab, coherent): six grounds + 2 failed chevron tries, palette locked to cream/khaki/slate/black = 8 gens; with the Apollo set 16 of the cap 16. `art/handoff/card-backgrounds/ink/`, board `docs/art/boards/card-backgrounds-ink.png`.

Tower card emblems (21 Dec, user feedback, cap 12, 11 gens): skill, upgrade (from the skill), gear (anvil), bundle (two potions, no scroll), spell (scroll); img2img from today's vignettes with the five ink colours forced. `art/handoff/card-emblems/`, board `docs/art/boards/card-emblems.png`.

Card emblems v2 (21 Dec, cap 12, 11 gens + 1 job that returned nothing): skill A fist / B book / C blade, gear anvil in profile with hammer, spell big khaki scroll; no init image, five ink colours forced. `art/handoff/card-emblems/v2/`, board `docs/art/boards/card-emblems-v2.png`.

Card emblems v3 (21 Dec, cap 10, 10 gens): skill = book B, upgrade = book + ^ arrows, stat point = hand on a web, gear = anvil + visible hammer, spell = detailed scroll. `art/handoff/card-emblems/v3/`, board `docs/art/boards/card-emblems-v3.png`.

Card emblems v4 (21 Dec, cap 8, 8 gens): gear from the user's reference (classic anvil + floating sledge), upgrade = closed book + one clean arrow, spell without the central seal, stat point = the raised fist (v2 A, 0 gens). `art/handoff/card-emblems/v4/`, board `docs/art/boards/card-emblems-v4.png`.

Card emblems v5 (21 Dec, cap 10): gear shaded (done); the upgrade arrow and the scroll seal could not be changed by img2img (3 + 3 tries), real inpaint = 10 gens each; v3 kept for both. `art/handoff/card-emblems/v5/`, board `docs/art/boards/card-emblems-v5.png`.

Card emblems, final (21 Dec, cap 20, 20 gens): two PixelLab inpaints of the v3 pictures (the upgrade arrow made one clean up-arrow; the scroll's red shield seal removed). Final set handed to UX-2: skill_book, skill_rank_up, loot_equipment, spell_damage, stat_point. `art/handoff/card-emblems/final/`, board `docs/art/boards/card-emblems-final.png`.

Card backgrounds: the user chose the INK set (21 Dec); copied into the hand-off `art/handoff/card-emblems/final/grounds/`; the code-stamped upgrade fallback and the failed painted try removed.

## Supplies emblem (loot_item), 21 Dec

Two potions instead of potion + scroll, for the supplies (bundle) card. PixelLab `create_image_pixflux`, init = `assets/visuals/tower_cards/loot_item.png`, ink five-colour palette, 96x64, no background. Four tries, strengths 60/80/110/40 (seeds 101-104); kept strength 80 (seed 102): red round flask + tall khaki bottle, no scroll, no specks. Cost 4 gens (cap 8). Files: `art/handoff/card-emblems/final/loot_item.png` (full picture), `keyed/emblem_loot_item.png` (ground transparent). Board: `docs/art/boards/loot-item-emblem.png` (today / new on the potion ground). Raw: `art/pixellab-emblems/raw/loot2_*.png`.

## Card grounds, Apollo fix (22 Dec)
die, gear, purse, spell grounds of `art/handoff/card-backgrounds/` remapped with `tool/apollo_remap.py` (palette apollo+cores, 8-bit), no generations. Greys and mauves move to Apollo's warmer/saturated colours; the spell ground goes from grey-violet to vivid purple. Board (top original, bottom remapped): `docs/art/boards/card-grounds-apollo-fix.png`.

## Spell card ground redraw (22 Dec)
`card_bg_spell.png` redrawn in PixelLab (`create_image_pixflux`, 96x64, no init, palette = ten calm Apollo colours: navy/purple/slate/grey ramp, `art/pixellab-spellground/palette.png`). 5 tries (3 with/without init on the original, 2 without the brown colours), seeds 11-15; kept seed 15: navy page, slate studded frame, calm centre. Cost 5 gens (cap 10). Board: `docs/art/boards/card-spell-ground.png` (original / remapped / new / new + scroll / original + scroll). Raw tries: `art/pixellab-spellground/raw/`.

## Card details panels, concepts (22 Dec)
Three directions for the lower half of the Tower card, 96x80, PixelLab `create_image_pixflux` with the matching ground's colours forced (`art/pixellab-panels/gen.py`). 10 tries (A x2, B x7 incl. a redo of the linen, C x1), seeds 21-22; cost 10 gens (cap 12). Kept files in `art/proposals/card-details-panels/` (BRIEF.md); raw in `art/pixellab-panels/raw/`. Board: `docs/art/boards/card-details-panels.png` (today / A / B / C on Shadow Step, Forged Claymore, Flasks; the text is an Art mock). Not handed over until the user picks.

## Card details panels, hand-off (22 Dec)
The user picked B. Six panels from `art/proposals/card-details-panels/` copied as `art/handoff/card-panels/card_panel_{skill,gear,potion,spell,die,purse}.png` (8-bit, Apollo-checked, no remap needed), with BRIEF.md (text colour per kind). No new generations.

## Spell panel fix (23 Dec)
`card_panel_spell.png` redrawn: the first panel left about 10 px of near-black margin. New one from PixelLab `create_image_pixflux` (96x80, no init, the spell panel's five slate colours forced, prompt: page fills to the edge, frame 1 px from the edge, small corners, no shadow); 3 tries (seeds 31-33), kept 31. Cost 3 gens (cap 5). Frame line 1 px from every edge, flat centre about 92x68, 5 Apollo colours, 8-bit. Raw: `art/pixellab-panels/raw/1[0-2]_spell2_*.png`.

## Green Descent foe samples (22 Dec)
Thorn Liana, Stone Sentinel, Crow Expedition: PixelLab `create_character` v3, 48 px, low top-down, chibi, dark green/grey + one amber accent (`art/pixellab-descent-foes/gen.py`, ids in jobs.json). 4 characters x 2 gens = 8 gens of the cap 15 (the first Thorn Liana had a skull head; redone as leaves + flower bud). South stills in `art/proposals/descent-foes/`, all 8 directions in `art/pixellab-descent-foes/raw/`. Board `docs/art/boards/descent-foe-samples.png`. Not handed over: the user decides on the rest.

## Green Descent foe stills, all 13 (22 Dec)
Cap 55 (the 8 gens of the first three samples not counted). Spent 27 on stills: v3 characters 2 gens each for thorn_liana (redo: lime body, orange bud, no face), moss_warden, bone_keeper, lantern_husk, relic_hunters, strangler_fig = 12; pixflux 48x48 south stills 1 gen a try for howler_pack, jaguar (3 tries: black, cub, golden prowler kept), caiman (2), leafcutters (3: one giant ant with a leaf sail kept), waking_finger (5: a stone hand with a raised finger kept) = 15. Stone Sentinel and Crow Expedition unchanged. Files `art/proposals/descent-foes/descent_<id>_south.png` (48x48 PNG8, own palette), raw in `art/pixellab-descent-foes/raw*` (`gen.py`, `beasts.py`, `stills.py`). Board `docs/art/boards/descent-foes-stills.png`. Guardian animations wait for the user's OK.

Descent stills touch-ups (22 Dec): jaguar redrawn as a heavy adult golden cat (2 tries, jaguar3), howler_pack's grey ground strip removed by code (47 px, 0 gens), waking_finger redrawn at 60x60 as a light stone fist with a raised finger and amber cracks (4 tries: two pillars, then hand6). 6 gens; running cost 33 of 55.

Jaguar mirrored by code to face left (toward the hero); the other 12 face the front or the left (checked at 3x). 0 gens.

## Green Descent guardian animations (22-23 Dec)
`animate_image` from each south still padded to 64x64, 8 frames, 1 gen a clip (`art/pixellab-descent-foes/anim.py`, `anim_fetch.py`, `anim_assemble.py`: crop back, snap to the still's palette, frame 0 = the still, specks cleared). First pass 8 gens (idle + attack x4); redone 4 attacks/idles that ended in smoke, bursts or an explosion with a stricter "no effects" prompt (4) plus 2 tries for the sentinel's attack (swing instead of smash) = 14. Descent total 47 of the cap 55 (stills 33 + clips 14). Files: `art/handoff/descent-foes/` (13 stills, 4 x idle + attack strips, json, BRIEF.md). Board `docs/art/boards/descent-guardians-anim.png`, GIFs `descent-anim-<id>-{idle,attack}.gif`.

Mirrored moss_warden and bone_keeper by code (still, idle, attack) so the blows land toward the hero on the left; 0 gens; hand-off folder refreshed. Descent cost stays 47 of 55.

## Clan fighters, six allies as stills (23 Dec)
Step one of the clan fighter who joins the hero for 2-3 floors (user GO via the Manager, cap 12). PixelLab `create_character` v3, 48 px, low top-down, default proportions, one try each at 2 gens = 12 of 12 (`art/pixellab-clan-fighters/gen.py`; the tool takes no seed, so none to note; character ids in `jobs.json`, all 8 directions in `raw/<id>/Idle/rotations/`). Lantern warden (blue tabard, steel helm, spear and hanging lantern), Grey Vigil watcher (grey hooded cloak, gold eye badge and staff), Mire courtier (swamp-green coat and cap, leaf embroidery, rapier), Salt Crow (dark coat, crimson sash, crow-feather mantle, cutlass), Cinder Compact blade (leather jerkin, orange scarf, sword with an ember edge), Ashen Penitent (pale ash-grey robe, violet sash, flame censer). East and north views snapped to Apollo+cores (hard alpha, PNG8) in `art/proposals/clan-fighters/<id>_{east,north}.png`. Board `docs/art/boards/clan-fighters.png` (east and north at x4, hero + ally facing right and the party from behind on Tower plate h1 at x2, with each clan banner). No idle, bust or head yet; not handed over.

## Foes facing the player: count and first batch (23 Dec, 0 gens)
Tower ordinary pool counted from towerPoolOf (18 ids) and the Descent (13 foes + Gardener); 11 of the Tower's 18 already have an unused south view in the 8-direction exports (the live west figures were cut from the same characters). Board of six from the first floors beside the warrior seen from behind (existing exports, nothing generated): `docs/art/boards/foes-south-first-batch.png` (west figure and south figure side by side, and on Tower plate h1 at x2).

## Venomous Ambush painted effect, trial (23 Dec)
One painted strip for the merged skill: code composite of Backstab (fx_pierce) and Poison Blade (fx_poison) as the init, pixflux 96x96 still (seed 71, strength 140, Apollo forced, 1 gen), animate_image 8 frames at 96x96 twice (seeds 5 and 6, 2 gens each; the second kept). Cost 5 of 6. `art/proposals/venom-slash/fx_venom_slash.png` (864x96, 9 frames), BRIEF.md, boards `venom-slash-strip.png`, `venom-slash-vs-today.gif`. Scripts `art/pixellab-venom/`. Not wired.

## Five Tower foes with all 8 directions, and the Ashen Penitent redo (23 Dec)
`art/pixellab-foes-six/gen.py`: v3 characters, 48 px, low top-down, 2 gens each, no seed (ids in jobs.json): bone_sexton, catacomb_ghoul, drowned_pilgrim, hollow_reflection, unmade_knight = 10 gens (cap 12). The void hound is NOT made: v3 from text draws a two-legged figure (a quadruped needs a reference image or the pro-flash template route), stopped as asked. West and south views in `art/proposals/foes-six/<id>_{west,south}.png` (48x48 PNG8, own palette, not Apollo-snapped like the other foes), all 8 directions raw in `art/pixellab-foes-six/raw/`. Board `docs/art/boards/foes-six.png`. Ashen Penitent redo (2 gens): no hood, a shaved ash-marked head, a deep violet robe and sash, censer kept; east/north snapped to Apollo in `art/proposals/clan-fighters/ashen_penitent2_{east,north}.png`; board `docs/art/boards/clan-penitent-redo.png` (all six clans, old and new Penitent). Not handed over.

## Foes redrawn in the live style (first one), clan idles, void hound front (23 Dec)
User: "redraw to match the actual art" (five new Tower foes), cap 10 for all five. Method: a pixflux re-skin of a live foe's south sprite (Inquisition warden, strength 150, Apollo forced, flat/low detail, 1 gen) then a v3 character from that picture as the reference (48 px, 8 directions, 1 gen): `art/pixellab-foes-redo/gen.py`. First piece: bone_sexton, **2 gens**; files `art/proposals/foes-redo/bone_sexton_<8 directions>.png` (Apollo snapped, PNG8); board `docs/art/boards/foe-redo-sexton.png` (old v1, new, four live foes at x3, and at game size). The other four wait for the user's yes.
Ashen Penitent: the user keeps the OLD pale-hood one; `ashen_penitent2_*` dropped (files removed). Clan idles: `animate_image` 8 frames from each east still padded to 64x64, **6 gens** (1 each, seed 5), cropped back, snapped to the still's own palette, frame 0 = the still, specks outside the still's silhouette (+2 px) cleared: `art/proposals/clan-fighters/<id>_idle_east_8f.png` (384x48), GIFs `docs/art/boards/clan-idle-<id>.gif`, board `clan-idles.png`. Void hound front picture: pixflux 60x60 from the live plague hound's south still, Apollo forced, **2 gens** (the first kept the plague hound's red-brown palette), `art/proposals/foes-redo/void_hound_south.png`, board `docs/art/boards/void-hound-front.png`. Total 10 gens. Not handed over.

Clan idle specks erased by code (0 gens): the head and shoulders of the Lantern warden, Vigil watcher, Mire courtier and Cinder blade keep only the still's outline in frames 4-7 (the Lantern's white blob off the hand too). North-facing idles for the six, for planning only: 1 gen each (animate_image from the north still padded to 64x64), 6, about 8 with retries; not made.

## Four more Tower foes in the live style, void hound v2, clan fighters handed over (23 Dec)
User: "New Sexton is good, redraw accordingly the others". Same method as the sexton (pixflux re-skin of a close live foe's south sprite at strength 120, Apollo forced, then a v3 character from that picture): catacomb_ghoul from the street bandit, drowned_pilgrim from the Inquisition auxiliary, hollow_reflection from the white soldier, unmade_knight from the wreck scavenger. **8 gens** (4 + 4), with the sexton's 2 the full cap of 10. Files `art/proposals/foes-redo/<id>_<8 directions>.png` (Apollo snapped PNG8), board `docs/art/boards/foe-redo-four.png` (v1, NEW and the live base per foe, and at game size). Honest: the style now matches; the pilgrim reads well, but the ghoul's arms are not long, the reflection's face is dark purple, not silver, and the knight has no sword (the signs of 12 Dec were lost in the re-skin); no retry was possible inside the cap.
Void hound v2 (user: darker and more terrible): pixflux 60x60 with a dark Apollo subset forced (near-black greys, white teeth, orange fire), two tries (init = v1 at strength 70, and no init): **2 gens**, the 4 allowed are spent. Kept `void_hound_south.png` (near-black, gaunt, open jaws, burning orange eyes, smoky edges); alternative `void_hound_south_alt.png`. Board `docs/art/boards/void-hound-front-2.png`.
Clan fighters (six stills, east and north, and the 8-frame east idles) staged in `art/handoff/clan-fighters/` with BRIEF.md for UX-2 (453). North idles wait.

Clan fighters, north idles (user approved P3b): animate_image 8 frames from each north still padded to 64x64, 6 gens (1 each, seed 5; cap 8), same snap and frame 0 = the still: art/proposals/clan-fighters/<id>_idle_north_8f.png, GIFs docs/art/boards/clan-idle-north-<id>.gif, board clan-idles-north.png; staged in art/handoff/clan-fighters/ for UX-2 (2.10.458).

## Void hound views, ghoul/pilgrim/knight redo 2 (23 Dec)
User: "First hound, make its views, and redraw the three". Void hound: a v3 character with a dog template (quadruped) from the approved front picture as the reference, 60 px, all 8 directions, **1 gen** (cap 2): `art/proposals/foes-redo/void_hound_<8 directions>.png` (Apollo snapped PNG8; the alt was dropped). Ghoul, pilgrim, knight redo 2, **6 gens** (cap 6): a pixflux re-skin from the 12 Dec south picture (strength 100, so the signs stay) then a v3 character from it: ghoul with arms to the knees, pilgrim with pale grey-blue skin, empty eyes, weed and a lantern staff, knight with a sword and violet marks. Files `art/proposals/foes-redo/{catacomb_ghoul,drowned_pilgrim,unmade_knight}_<8 directions>.png` (redo 1 moved to `prev/`). Board `docs/art/boards/foe-redo-three-hound-views.png` (12 Dec, redo 1, redo 2 and the live base per foe; game size; the hound's 8 views). Total 7 gens.

North idles: the weapon of the Mire courtier (rapier), Salt Crow (cutlass) and Vigil watcher (staff tip) restored from the still in the frames where it shrank (frames 4 to 7), by code, 0 gens; strips refreshed in art/handoff/clan-fighters/.

Six Tower foes (sexton, ghoul, pilgrim, reflection, void hound, knight) approved by the user and handed to UX-2 for 2.10.458: art/handoff/foes-six/ (8 directions each, BRIEF.md with ids, sizes, feet rows). 0 gens.

Slum thug seen from the front (user: one more drawing, cap 2, story fights keep the current side view): the live side figure is assets/visuals/fighters/axe_soldier_idle_west.png (64x64). pixflux re-skin from it, 64x64, Apollo forced, 2 tries (**2 gens**): try 1 (strength 90) came out front-facing but with a green vest and red-brown hair; try 2 (strength 130, colours in the prompt) was the same man but stayed three-quarter. Kept try 1 and recoloured it by hand (code): green vest to tan, red-brown hair and beard to grey, blue-grey trousers to brown, all Apollo colours: art/proposals/foes-redo/slum_thug_south.png (64x64 PNG8, feet row 58). Board docs/art/boards/slum-thug-front.png. Raw tries art/pixellab-foes-redo/raw/thug_12*.png, thug_13.png. Not handed over.

Slum thug front, hand recolour and size (Manager: sandy hair and beard, dull tan-brown quilted coat, brown trousers, grey steel shoulder plate, warm skin, about 46 px): by code, 0 gens (art/pixellab-foes-redo/thug_recolour.py): try 1 recoloured with the live side figure's own colours (14 colours, not Apollo, like the live foe), pauldron painted grey on the shoulder, then box-downscaled to 46 px tall and snapped back to those colours (hard pixels), feet row 56 like the live figure. art/proposals/foes-redo/slum_thug_south.png (64x64 PNG8); board docs/art/boards/slum-thug-front.png. Total still 2 gens.

## Style test: Cinder blade by pro + concept + the ronin as style character (23 Dec)
User: 'Yes, try it on the Cinder blade', cap 12. create_character mode pro, concept_image = the Cinder blade's south picture, style_character_id = the ronin 3cd4c1e2-a9b9-4b5b-945a-a219c084b7bd, size 48, view side: **10 gens** (the quoted price), 8 directions, id fdec39dc-de80-4695-8c39-32b1824eb629. The server took concept + style character together. Result: chibi proportions like the ronin (head about 43% of the height, against 31% for the v3 one), brown hair, orange scarf, dark leather, glowing ember blade, young face. Files art/proposals/clan-pro/cinder_blade_<8 directions>.png (own palette), raw art/pixellab-style-test/raw/cinder_pro/, board docs/art/boards/style-test-cinder-pro.png (today, new, ronin, street bandit, Inquisition soldier: side, front, back, with the head share; game size in the foe-side and party-from-behind panels). Head shares read by eye on a row grid: ronin 43%, street bandit 43%, Inquisition soldier 48%, Cinder blade today 31%, Cinder blade new 43%. Not handed over.

Slum thug front handed to UX-2 for 2.10.459 (user approved the hand-corrected 46 px version): art/handoff/slum-thug/. 0 gens.

## Clan fighters redone with pro + the ronin as style character: group 1 (23 Dec)
User: 'Cinder blade approved, redo all the others', budget 82 gens. Lantern warden first (10, head 38%, held), then Vigil watcher, Mire courtier, Salt Crow, Ashen Penitent (the pale hood) (40): create_character pro, concept = each one's approved south picture, style character = the ronin, 48 px, side view, 10 gens each, ids in art/pixellab-style-test/pro_ids.json. Spent 50 of 82 (the Cinder blade's 10 not counted). Head share by eye: Lantern 38, Vigil 35, Mire 39, Salt Crow 40, Penitent 42 (ronin 43, bandit 43, soldier 48; the old v3 ones about 30). Files art/proposals/clan-pro/<id>_<8 directions>.png (PNG8, own palette), boards docs/art/boards/style-test-group1.png and style-test-<id>-pro.png (today vs new, front/side/back, game size). The new Cinder blade stills are in art/handoff/clan-fighters/ (UX-2); the other old ones stay on hold. Method written into ART-DIRECTION.md and design-characters.md.

Group 2 (23 Dec): movement for the six pro-style fighters, east and north, 12 gens (animate_image, 8 frames, 1 each; total 62 of the 82): art/pixellab-style-test/idle_pro.py, idle_pro_fetch.py, idle_pro_assemble.py. PixelLab's raw clips blinked, puffed and changed the weapons, so only the cloth/flame/glow boxes are taken from the frames and everything else is the still (head, body, hands, weapons, feet exactly; cloth never shrinks and grows at most 2 px; the lantern glow dims by colour only). Mire courtier coat flattened to plain green in all 8 directions by code first (art/pixellab-style-test/mire_flat.py, 0 gens). Files art/proposals/clan-pro/idle/ and art/handoff/clan-fighters/ (staged). GIF docs/art/boards/clan-idles-pro-six.gif.

Idles, leftovers and breath (23 Dec, 0 gens): colour allow-lists inside the cloth boxes (only the still's own colours may appear) and tighter boxes remove the Salt Crow skin patch and the Lantern warden's stray pixels; version B adds a breath by code (art/pixellab-style-test/breath.py): rule of lib/widgets/foe_breath.dart (45% split, 1 px, the opened row filled from below), weapons and hanging cloth rise with the arms. art/proposals/clan-pro/idle_breath/, art/handoff/clan-fighters/with-breath/, GIF docs/art/boards/clan-idles-pro-breath-compare.gif.

Breath seam fix (23 Dec, 0 gens): the row opened by the rise takes the cloth colour above when the row below is a dark outline (Lantern warden back, frames 3 to 6, flashed a black line); checked on the six in both views (dark-row excess at the seam negative on frames 2 to 5). If B is chosen FoeBreath must be OFF for the six.

## Group 3: ghoul and unmade knight with pro + the ronin as style character (23 Dec)
20 gens (10 each; the budget of 82 is spent: 12 + 50 + 12 + 20 minus the Cinder blade's 10 counted before). create_character pro, concept = each one's latest picture (redo 2 south), style character = the ronin, 48 px, side view, ids dd696631-9480-4405-85f0-8953248b05a2 (ghoul) and 34d5bc84-ee3b-4cee-a8fa-87fa730a17e8 (knight). Ghoul: hunched horror in a torn rust hood, grey-green skin, red eyes, open toothed mouth, claws to the knees; head share about 46% front, 41% side. Knight: closed visor, no face, plate cracked with violet light, torn dark red cape, a sword in hand, big helmet head: 41% front, 38% side. Files art/proposals/foes-pro/<id>_<8 directions>.png (own palette), board docs/art/boards/foe-pro-ghoul-knight.png. Not handed over.

Unmade knight, two hand corrections by code (23 Dec, user: 'Approved' with corrections, 0 gens): art/pixellab-style-test/knight_fix.py: (1) a longer, broader sword (31 px long, 4 wide, light top edge, shade, a gold crossguard at the fist) redrawn over each view's own sword line, so the tip stays inside a 64x64 canvas (the figure at offset (8,10), feet row 56, like the slum thug), in all 8 directions; (2) the violet cracks rebuilt: the four clearest marks kept as a light violet core (D9B8FF) with a dark violet edge (7B3FA3), the other crack stains and dark specks painted over with the armour's colour; no glow. Files art/proposals/foes-pro/knight/unmade_knight_<8 directions>.png; board docs/art/boards/foe-pro-knight-corrected.png (old, approved, corrected, sexton, soldier, and the foes panel at scale 1.0 and 1.15). Not handed over until the Manager has checked it.

## Pro + ronin programme, closed (23 Dec): exact generation count
Since the Cinder blade style test: Cinder blade 10 (the test) + group 1 (Lantern warden 10, Vigil watcher 10, Mire courtier 10, Salt Crow 10, Ashen Penitent 10) = 50 + group 2 (idles for the six, east and north, 1 gen a clip) = 12 + group 3 (catacomb ghoul 10, unmade knight 10) = 20 = **92 generations** (the 82 approved after the test, all spent, plus the test's 10). Nothing was spent on Pro Flash. Everything else of the day is in the entries above (spell panel fix 3, clan fighters stills 12, venom trial 5, five foes + penitent redo 12, sexton + hound front + clan idles 10, four foes + hound v2 10, hound views + three redraws 7, north idles 6, slum thug 2): my tally of 23 December's entries is 159 generations in all with the 92 (the spell ground and the details panels, 5 + 10, were 22 December). Hand-offs: art/handoff/clan-fighters/ (six stills east/north, six idles with the breath baked in), art/handoff/foes-pro/ (ghoul 48 px, knight 64 px canvas with the feet on row 56), art/handoff/foes-six/ (sexton, pilgrim, reflection, void hound), art/handoff/slum-thug/. Method written into ART-DIRECTION.md and design-characters.md: pro + the ronin as style character + the approved picture as concept, 10 gens a character, a comparison board with the head's share on every new character; v3 no longer used for people.

## Pouch A (leather drawstring), first closed pouch (23 Dec)
Go from the user via the Manager, cap 15 gens, UX-3's sizes: loot pouch 56x72 canvas (bag on rows 10-70, feet row 70, top ~10 px empty, empty cream medallion ~20 px, one neutral tan bag that UX tints by palette swap, 1 px outline in the darkest Apollo ink, light top-left, no dither, no shadow), three states (closed, string pulled, open), and six clan pouches on 60x100 with a ~36 px cream emblem disc. First try: create_image_pixflux 56x72, seed 201, init = UX-3's option A closed pouch (cropped from docs/ux-shots/pouch-designs/concepts.png on claude/ux-3-shots, medallion emptied, resized to 50x61, at strength 130), Apollo forced, no background, flat shading, low detail. Prompt in art/pixellab-pouch/gen.py. **1 gen of 15.** The outline ring was recoloured to 090A14 by code. Files art/pixellab-pouch/raw/closed_0.png (raw), closed_a_outline.png; board docs/art/boards/pouch-a-closed.png. Waiting for the Manager's OK before the other states.

## Gardener, boss-scene set: estimate and front view (23 Dec, 0 gens so far)
descent_gardener has only an east idle (assets/visuals/descent/gardener_idle_east.png, 4 frames of 48x48) and the plate. The front view is the existing character's south view (art/pixellab-descent/handoff/gardener/gardener_south.png, 48x48, all 8 directions exist): 0 gens. Board docs/art/boards/gardener-front.png (the front view beside the east view, the ronin, the bandit, and on the Gardener plate). Idle strip (8 frames from the south still, cloth, moss, lantern glow) 1 to 2 gens; attack strip 2 to 3. Total estimate 4 to 6, cap 25. Waiting for UX-2's exact file names and sizes and the Manager's OK.

### Pouch A: string and tag by hand (0 gens)
`art/pixellab-pouch/string_fix.py` takes the first picture (`closed_a_outline.png`), removes the red bauble, and draws option A's cream string from the neck knot over the right shoulder to a small dark red tag (`closed_string.png`, 56×72, 17 colours, Apollo + outline 090A14). Board: `docs/art/boards/pouch-a-closed-string.png`. Cost: 0 gens (total for pouch A: 1 of 15).

### Gardener colour pass (0 gens)
`art/pixellab-descent/gardener-pass/calm.py`: moss to two greens (25562E, 75A743), cloak browns to three tones with a 3x3 majority filter, beard to three tones; lantern and face untouched. Result `gardener_south_calm.png` (south only for now). Board: `docs/art/boards/gardener-colour-pass.png`.

### Costume characters 1a, 2a, 3a (24 Dec, Manager's request from the user's three costume ideas in words; cap 27 for nine)
Method: create_image_pixflux, 64x64, init_image = the ronin's south still (chibi body, outline, size), strength 400 (kept the ronin whole, rejected), 120 (costume applied, hats weak), 90 (good), no forced palette, prompts in art/pixellab-costume/gen.py. 3 tries x 3 characters = 9 gens. Kept: art/proposals/costume-chars/ (1a duelist, 2a heavy guard, 3a hunter, try 3, south views). Board: docs/art/boards/costume-chars-first3.png. Not handed over (Manager first).

### Costume characters, the set of nine (24 Dec, after the user kept the first duelist and heavy guard, try 3)
Method as try 3 (pixflux image-to-image on the ronin's south still, 64x64, strength 90, own palettes, no code hats): 3a, 1b, 1c, 2b, 2c, 3b, 3c first tries (7 gens, seed 5), then second tries for 3a, 1c, 2b, 2c, 3b, 3c (6 gens, seed 6, prompts sharpened: flat slab hats, drum crowns, tunic with no bare chest, tall cylinder hat). Total for the nine so far 23 of 27 (9 + 1 hunter shading pass on the painted version + 13). Chosen set in art/proposals/costume-chars/set9/, board docs/art/boards/costume-chars-nine.png. A code repaint of the hats (art/pixellab-costume/hats.py) was tried and dropped (it hid the faces).

### The Gleaners (3a hunter Kestrel, 3b mini-boss Sheaf-King, 3c guide Pell): dropped by the user, 24 December
The user's decision ("Remove the gleaners"). No animation, no hand-off, no more work. Their files left the set (they stay in the branch's history; raw tries in art/pixellab-costume/raw/ are kept as working files). Six characters remain: 1a, 1b, 1c, 2a, 2b, 2c (board docs/art/boards/costume-chars-six-names.png, files art/proposals/costume-chars/set9/). Generations used for the nine: 26 of 27.

## Generated fight-view plates (new camera), approved 24 Dec 2026
All ten approved by the user: T1, T2, T3, T4 (Tower floors 1-9, 11-14, 16-19, 21-29), T15, T25, D1-D4 (Descent). 180x320, `art/handoff/fight-view-generated/`, limits in `fight_view_generated.json`. Text-to-image (pixen, seed 3; D3 seed 4), T1 and T2 retried with real red cloth (`gen5.py` T1R/T2R), T3 clean, T4 = broader terrace retry. 27 of 28 gens (T1-T4 first pass 12, six others 7+4, T1/T2 img2img trial 2, T1R/T2R 2). Scripts `art/pixellab-colossus/gen5.py`, `gen6.py`, `finish5.py`; sheet `docs/art/boards/fight-view-generated-ten.png`.

## Head-on Descent animals (jaguar, caiman, leafcutters), 24 Dec 2026: NOT USED
6 gens (`art/pixellab-descent-fronts/`, files in `art/handoff/descent-fronts/`, strip `docs/art/boards/descent-fronts-old-new.png`). The user kept today's three-quarter stills (the new ones lost the caiman's teeth and eye, the jaguar's rosettes, the ants' eyes). Nothing wired. Also made, 0 gens: `white_soldier_south.png`, `wreck_scavenger_south.png` (art/handoff/foes-front/), for the Tower.

## Practice dummy, front view (candidates), 25 Dec 2026
`art/handoff/practice-dummy/dummy_{D,E,F}_south.png` (48x48), 6 gens: create_image_pixflux text-to-image, Apollo forced palette, seed 1 (A-E) and 2 (F). A, B, C (first prompt) drew small living people on a stump: dropped. Raw in `art/pixellab-dummy/raw/`, prompts in `gen.py`. Board `docs/art/boards/practice-dummy-candidates.png`. Not wired; the user picks.
Update 25 Dec: after the Manager's note (E reads as a thin robot) 2 more gens (G: init bandit = a target disc; no init = a thin mannequin; dropped), 8 of 9 in all. Final candidate **H** drawn by hand in code (`art/pixellab-dummy/hand.py`, 0 gens): `art/handoff/practice-dummy/dummy_H_south.png`, board `docs/art/boards/practice-dummy-final.png`. Not wired.

## "The tower lights up": two plates (Maps' brief, user approved 26 Dec). Cost stated before starting
Cap 20 gens in all, retries included. Plan: (1) Tower front, 30 equal windows: the facade skeleton and the 30 windows are drawn by code on plate_c3's own stone (exact positions from Maps' guide, 0 gens); PixelLab image-to-image polishes of the lit plate for texture and glow, 4 gens planned, 8 at most. (2) Descent stair, 24 lamps: the existing root stair kept; the lamp (about 8x12 with its hook) from PixelLab, 3 gens planned, 6 at most, placed by code along the stair. Dark plates are made from the lit ones in code (0 gens). Candidates on one board beside today's plate; nothing wired. Raw and scripts in `art/pixellab-lights/`.
Result 26 Dec: 4 of 20 gens used: Tower A (st140) and B (st200), stair st210 and st245 (`art/pixellab-lights/raw/`). Candidates in `art/handoff/tower-lights/`, board `docs/art/boards/tower-lights-candidates.png`. Not wired.
Update 26 Dec: Tower C (plate_c3 made regular, 0 gens), stair code dark lamps given glass and hook. Gens still 4 of 20.

**Closed 26 Dec 2026: "the tower lights up" approved by the user: Tower C (plate_c3 made regular, 30 windows, door below) and the code stair with 24 lamps.** Final files `art/handoff/tower-lights/tower_C_{lit,dark}.png`, `stair_code_{lit,dark}.png`, tables `tables.json`. 4 generations in all (Tower A and B, stair st210 and st245), none of them used in the end (A, B and the generated stair stay candidates only); 16 of the 20 unspent. Maps wires them.

## The 7 missing skill pictures, 27 Dec 2026 (user approved the batch: 14 images max)
`art/handoff/skill-pictures/<id>.png` 32x32: basic_focus (a drop of blue ink), basic_mend (a bandage with a red cross), edict_of_silence (a sealed edict scroll), glass_reflection (a mirror), hex_of_ill_luck (a die with a hex cross), rotting_mark (a rotting die), shroud_reflection (a hooded shroud with a returned crescent). create_image_pixflux 32x32, Apollo forced, seed 1 (focus retry seed 2 dropped). 8 gens of 14. Board `docs/art/boards/skill-pictures-seven.png`. Not wired; the user sees them first.
Update 27 Dec: after the Manager's notes the seven are redrawn at 16 px by hand (0 gens) inside the plate of their kind (diamond purple for Void, tan for Light), basic_focus a plain drop and basic_mend a bandage with a green thread (no red cross); the 32 px generated ones kept as reference in `generated_32/`. Board `docs/art/boards/skill-pictures-16-in-use.png`.

## Descent +2 helm and boots, 27 Dec 2026 (user approved the batch, 4 images max)
`art/handoff/descent-items/descent_plain_{helm,boots}.png` (Delver's Helm and Boots, ids descent_plain_helm, descent_plain_boots). create_image_pixflux 32x32 with the +1 neighbour as init (helm_iron_cap, boots_iron_shod), Apollo forced; luminance-warmed to the neighbour's ramp, boots' buckle recoloured grey. 3 gens of 4. Board `docs/art/boards/descent-armour-plus2.png`. Not wired.

### Approved by the user, 27 Dec 2026: the seven skill pictures and Delver's Helm and Boots
**Skill pictures (16x16, hand-pixelled by code, `art/handoff/skill-pictures/<id>.png`):** basic_focus, basic_mend, edict_of_silence (redrawn: pale scroll, two rolled ends, one red seal dot), glass_reflection, hex_of_ill_luck, rotting_mark, shroud_reflection. Symbols drawn from the PixelLab 32x32 pictures (`generated_32/`, create_image_pixflux, Apollo forced, seed 1 for all seven; basic_focus retry seed 2, dropped): 8 images. Five sit inside the existing diamond plates (purple Void, tan Light), basic_focus and basic_mend free-standing. Scripts `art/pixellab-skillpics/`.
**Items (32x32, `art/handoff/descent-items/`):** `descent_plain_helm.png` (Delver's Helm; helm 1 gen, seed 1, init helm_iron_cap, strength 90) and `descent_plain_boots.png` (Delver's Boots; boots 2 gens, seeds 1 and 2, init boots_iron_shod, strengths 90 and 110; seed 2 kept): 3 images. Scripts `art/pixellab-descent-items/`.
Total for the batch: 8 + 3 = 11 images (of 14 + 4 allowed).

## Cards and boosters, two directions (samples), 28 Dec 2026
`art/handoff/cards-boosters-samples/` (packets A and B, gear / supplies / crows, 3 states; frames A and B common / rare / legendary), boards `docs/art/boards/cards-boosters-packets.png` and `cards-boosters-frames.png`. 3 gens of 24: B's gear pack, create_image_pixflux 48x96 with a code skeleton as init (seed 1, strength 110 kept; seed 2 strength 170 and seed 3 text-only not used). Everything else by code. Raw in `art/pixellab-cards-boosters/raw/`. Not in assets/; the user chooses first.
Update 28 Dec (Manager's notes): B packets re-made in four materials (generated bodies: supplies, purse, crows seed 1 st 100; gear open seed 2 st 150), light stamped emblems, tears along the crimp, warm A tints, "better packet" pair (gear), warm frames v2 with bigger ornaments. 10 of 24 gens used in all (two frame-polish tries dropped). Files `art/handoff/cards-boosters-samples/`, boards as above.

## Whole-card drafts (28 Dec 2026, cap 28, 11 used)
create_image_pixflux 104x172, forced Apollo palette, text prompts in `art/pixellab-cards-boosters/genC.py` (leather, parchment, plate; seed 1) and `genC2.py` (tier tries, no visible change). Files `art/handoff/card-whole-drafts/`.

## Card gestures (28 to 29 Dec 2026): abstract cards in ink, Hokusai and Tonga
Method: PixelLab (`create_image_pixflux`, 256x256, forced Apollo palette, no init image, 1 gen each, `art/pixellab-cards-boosters/genK.py`) draws ONE gesture alone on a plain background; by hand: cut out, recoloured, placed 1:1 on a crisp vellum card (`cardR.py`, `cardT.py`, `cardX.py`). Raw files in `art/pixellab-cards-boosters/rawC/K_*`. Seeds 1 unless noted.
Chosen by the user (nine): ink circle (`g_ink`, an open enso brush circle with one tiny red dab), ink sweep (`i_sweep2`, seed 3, a thick black sweep with a wild dry end), ink drop (`i_drop`, a big drop with splashes); Hokusai arc (`g_wave`, a sweeping blue arc breaking into foam flecks), curl (`w_curl`), moon (`w_moon2`, seed 3, a flat blue disc cut by a thin line), spray (`w_spray2`, seed 2, a diagonal run of falling dabs); Tonga planes (`g_tonga`, two angular planes, flattened by hand) and band (`t_band`, a broad band cut by a black wedge, flattened by hand).
Dropped: ink split (`i_split2`, seed 2) and cross (`i_cross3`, seed 3), wave currents (`w_currents`), Tonga triangles (`t_tri`), steps (`t_step`), bars (`t_bars`). Not used: `i_split`, `i_cross`, `i_cross2`, `i_sweep`, `w_moon`, `w_spray`, `w_currents2` (tangled loops).
Earlier styles tried and dropped: parchment page and carved frames (`genC`, `genD`, `genE`, `genF`, `genG`), Japanese/Hokusai/Tongan/Indian borders and painted brush-mark cards (`genH`, `genI`, `genJ`, `genK` strokes). The Indian style was stopped by the user.
Cost: this card family used about 45 generations in all (the earlier drafts included); the last batch (gestures) 19 of its cap of 24. 5 kept in reserve.
Files for UX-2: `art/handoff/card-gestures-chosen/` (bare card, gesture layer, sprite, `gestures.json`); the ink rarities: `art/handoff/card-ink-rarities/`; boards in `docs/art/boards/` (`card-gestures-all-112-at-2x.png`, `card-gestures-chosen-9.png`, `card-ink-rarities.png`).


## Giants, calm idles by hand (29 Dec 2026, 0 generations)
- **Blank Judge, floor 10, standing**: FINAL (user approved). A new hand-made drawing from the old one (reaching arm removed, right half mirrored, robe painted as folds), `art/handoff/giant-judge-standing/judge_standing_free_v3_180x320.png` + `anim/` (slow 1 px breath, chain, long pauses, background 0 px). Earlier tries (lean/sway/breath/gestures, S1/S2) in `art/handoff/giant-idles`, `giant-judge-final`, `giant-judge-still`, `slow-breath`. Scripts `art/pixellab-cards-boosters/giantJ*.py`, `standJ*.py`.
- **Lantern giant** (`tower_lantern_giant`): `art/handoff/giant-lantern/` (breath 1 px, cage flame, robe lanterns' glow; 12.6 s loop; background 0 px outside the outline).
- Hero seen from behind, slow breath for the 25 dolls: `art/handoff/hero-north-breath/`.
- **Banner shroud** (`tower_banner_shroud`): `art/handoff/giant-shroud/` (breath 1 px, swaying hem; no snow strip, snow is weather of the plate; 14 s).
- **Claimant Morrow** (`claimant_morrow`): `art/handoff/giant-morrow/` (eye glow, sand trickle; 216 pixels ever change; 12 s).
- **Void Sovereign** (`void_sovereign`): `art/handoff/giant-void-sovereign/` (breath of upper body, stairs glow; the sky through his chest is plate; 14 s).
- Titan (`descent_waking_finger`): leans/reaches as drawn; waiting for the Manager's pick (keep pose / hand-made standing / PixelLab).
