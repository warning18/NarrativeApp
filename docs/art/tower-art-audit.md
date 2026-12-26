# Tower art audit (read-only, Art, 29 November 2026; on main 9597e20f, v2.10.50)

Method: read `lib/screens/tower/**`, `lib/widgets/fight_sprites.dart`, `lib/utils/pixel_icons/enemy_icons.dart`, `lib/data/tower/*` (the floors, the pools), and the bundled `assets/`. Nothing generated; costs are estimates for the Manager.
How the Tower draws a foe: `enemyFightSprite(id)` (fight_sprites.dart, the table `_enemySprites`, 29 lines) gives a fighter sprite from `assets/visuals/fighters/`; `InkFigure` recolours it to ink greys at load (code). **A foe with no line in the table has no figure at all**: `InkFigure` / the fight shows only its card. Only `*_idle_west.png` and the heroes' `*_idle_east.png` are bundled; no south or north frame anywhere.

## 1. The Tower shows it and there is NO art at all
| Screen / element | Foe | Now | Missing | Needs |
|---|---|---|---|---|
| Floor 5 warden (fight, figure) | smuggler_captain | no `_enemySprites` line: card only | west sprite | **UX wiring only**: `smuggler_captain_west.png` exists in `art/pixellab-boss-rotations/handoff/` (dark, 48 px) |
| Floor 5 warden | kroll_the_branded | no line | sprite | wiring only: his own new character, `handoff/kroll_the_branded_*` |
| Floor 15 warden | hollow_court_inquisitor | no line | sprite | wiring only (new character, `handoff/`) |
| Floor 15 warden | knell_keeper | no line | sprite | wiring only (`handoff/knell_keeper_*`) |
| Floor 15 warden | horn_taker | no line | sprite | wiring only |
| Floor 25 warden | strand_colossus | no line | sprite | wiring only |
| Floor 25 warden | glass_shepherd | no line | sprite | wiring only |
| Floor 25 warden | white_admiral | no line | sprite | wiring only (`handoff/white_admiral_*`) |
| Floor 25 warden | tear_spawn | no line | sprite | wiring only with the tear herald **stand-in** (`handoff/tear_spawn_*`, the herald); own design = new character, 10 generations |
| Floor 25 warden | void_manifestation | no line | sprite | wiring only |
| Floor 25 warden | inquisition_penitent | no line | sprite | wiring only (new character) |
| Ordinary pool, band 1 to 3 | cultist_acolyte | no line | sprite | wiring only: its character exists (`art/pixellab-enemies2/raw/cultist_acolyte`), west frame to export, 0 generations |
| Ordinary pool | void_wisp | no line | sprite | wiring only (`art/pixellab-chars7/final_dark/void_wisp/west.png`) |
| Every boss / warden fight | the foe facing south and the hero facing north | only west and east frames bundled | south and north frames | wiring only: `art/pixellab-boss-rotations/handoff/<id>_{south,north,east,west}.png` for all 20 bosses and wardens, and the 7 heroes' north |
| Event pictures | the rival duel, the setback, the shortcut | tags with a stock icon only; no plate, no figure (`towerEventPlate` has parley, merchant, bargain only) | a picture for each | PixelLab, about 3 vignettes (96 x 64, tarot style) = 3 to 4 generations; or leave as tags |
Count: of the **20 Tower bosses and wardens**, only rat_matriarch, plague_hound and void_sovereign wear their own sprite; **11 have none** (the wardens above; plus two ordinary foes with none), and **6 wear another foe's** (section 2: the legate, Morrow, Renn, brine_jack, the zealot, the purifier).

## 2. Stand-in art (code-drawn, borrowed, or a placeholder)
| Screen / element | What is there now | What is missing | Needs |
|---|---|---|---|
| Floor 10 boss figure | inquisition_legate wears `watchman` | its own sprite | wiring only: the new legate character (`handoff/inquisition_legate_*`, dark, 48 px) |
| Floor 20 boss figure | claimant_morrow wears `knight_cape` | own sprite | wiring only: `handoff/claimant_morrow_*` (60 px) |
| Wardens' figures | dock_overseer wears `pole_arm`; brine_jack `spear_merc`; hollow_court_zealot and purifier_vell both `hooded_merc` | own sprites | wiring only for the zealot, the purifier and Renn (`handoff/`); **brine_jack has no character at all**: 10 generations, or keep the mercenary |
| Ordinary foe | slum_thug wears `axe_soldier` | own figure | wiring: the Noble Bouncer character exists (the head is cut from it); export a west frame, 0 generations |
| Foe icons and heads (fight slots, cards, "who fights") | `EnemyIcons._borrowed`: claimant_morrow shows **inquisition_high_warden's face**, wreck_scavenger the street bandit, brine_jack the smuggler captain, knell_keeper the zealot, purifier_vell the inquisition warden, glass_shepherd the hollow reflection | an own 32 px icon and an own head for each of the 6 | PixelLab for the icons: about 6 generations (+2 retries), from their characters (the legate, knell keeper, glass shepherd, purifier and Morrow all exist); heads: crops from the same characters, 0 generations; brine_jack needs its character (10) or stays a borrow |
| Coins and marks chip (floor header, Reroll and Banish) | `TowerCoinDisc`: a code-drawn gold disc; marks a pale square | a coin and a marks picture in the ink style | wiring only: the marks scrap and the fate coin icons exist (32 px); or 1 to 2 generations for an ink coin |
| Event and UI tags | stock Material icons: `trending_down` (setback), `stairs` (shortcut), `bolt` (rival), `timer_outlined`, `history`, `storefront_outlined` (merchant), `balance` (bargain), `verified_outlined` (parley), `favorite_border`, `auto_awesome` (boon), `local_fire_department` (Heat), `logout` (leave), `science` / `local_pharmacy` (potions in the spoils and the bundle card), `casino` (dice fallback), `warning_amber` | a pixel glyph for each, in the Apollo palette, matching the stat symbols and the bookmarks | PixelLab: about 10 glyphs at 24 px = 10 generations (+5 retries); the two potion ones are **wiring only** (the potion icons exist) |
| Dice in the dice panel | `inkDieSkin`: dice drawn by code (black, grey edge, red when lit) | PixelLab art (optional) | the approved cut-paper dice (d4 to d20, 44 px, `art/pixellab-cutpaper/final/`) were never wired: wiring only, if wanted |
| Dice on cards (`towerCardIcon`) | the old bone dice PNGs (`die_d*_bone_44.png`, colour) on an ink card | the ink look | wiring only: the cut-paper dice, as above |
| Gamble card back | `TowerCardBack`, drawn by code | (the user chose the code back) | none |
| Rules 2 loot, Rules 4 gamble and stat cards | pictures are wired (`loot_*`, `gamble_*`, `stat_point`) | the old "Core's placeholder words" comment in `tower_offer_view.dart` (lines 111 and 133) is now stale | UX comment only |
| Card stand-ins | `towerCardStandIn`: the colour Tower plates (`assets/visuals/tower/*.png`) for a skill, die, spell or oath without a vignette | none shown today (all kinds have a vignette) | none; the 14 colour plates are bundled but only reached by that fallback |

## 3. Art that exists but looks off
| Where | What | Fix |
|---|---|---|
| Heads (`assets/visuals/heads`, 80 files) | four native sizes: 64 x 46 (18), 80 x 43 (12), 96 x 46 (7), **20 x 17 (7: my crops of the new characters)**: they scale to very different sharpness in one head slot | UX to look; Art can re-crop all heads to one height at 0 generations |
| Item icons on the ink Tower screens | the 137 item icons are the colour chibi (user's pick); on a grey ink card they are the one loud thing (gear card, spoils, the Marks shop) | a decision, not a bug; optional ink-tinted variants made in code (`inkify.py`), 0 generations |
| Tower foe figures | the sprites are recoloured to five greys by luminance at load; the dark chibi foes (smuggler captain, the new characters) are already dark, so more of their detail may crush | check on a device; a lighter variant of the dark sprites is 0 generations in code |
| The two fight and floor plate families | the floor plates and the fight scenes (`tower_ink/fight_band*`, 360 x 640) are ink-grey recolours of the first colour plates (the user keeps them); the cards' vignettes are cut paper (cream, ink, red): two looks side by side | by the user's decision (kept); nothing to do |
| Heroes | all 7 callings have an east sprite; every other people wears its calling's figure (the dwarf and the orc their own); **a hero with no figure walks as the ronin placeholder** (`assets/visuals/walker`) | check which race and calling combos fall through |
| NPCs | three (`chandler`, `clerk`, `guardian`, 64 x 64 colour, recoloured in ink); no NPC for the rival or the clan merchants/guardians (`towerClans` events) | wiring or 3 characters if wanted (10 generations each) |

## Totals
- **Wiring only (0 generations):** the 13 missing wardens and ordinary foes' sprites (south and north frames included), the 4 stand-in boss sprites, the potion icons, the cut-paper dice, the marks and coin.
- **PixelLab:** the 6 foe icons (6 to 8), about 10 UI glyphs (10 to 15), 3 event pictures (3 to 4) = **about 20 to 27 generations**; plus 20 for brine_jack and tear_spawn if they must have their own figures.
