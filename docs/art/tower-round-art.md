# Tower art round: test and proposals (Art, 1 Dec 2026)

Docs only, no generations. Reviewed on `origin/main`: what the player sees, the files that ship (`assets/visuals/tower*`, `tower_ink`, `tower_cards`, heads, fighters, icons) and what is in flight (stairs plates, Part 2 set, clan pouches are excluded below).

## What I found

- Tower art in the APK is light: `tower/` 17 files, 218 KB; `tower_ink/` 23 files, 190 KB; `tower_cards/` 35 files, 37 KB. The weight is not the problem; consistency and dead files are.
- **Byte-identical duplicates.** `tower_ink/tower_band{1,2,3}.png` are the same files as `fight_band{1,2,3}_scene.png` (same git blob each). The hub plates and the fight scenes cannot diverge, and when the new stairs scenes replace the fight scenes, the hub keeps the old ones.
- **Dead colour plates.** `assets/visuals/tower/*.png` (14 colour plates, 200 KB) is reached only by `towerCardStandIn` in `tower_card_art.dart`; every card kind has a vignette in `tower_cards/`, so the fallback is not shown. The `tower/npc/` folder is used.
- **Three looks side by side:** fight scenes (about to be new stairs), hub / ward / boss plates (ink-grey recolours of the first colour plates), and cut-paper cards. The stairs plates will differ most from the ward and boss plates.
- **Foe sizes:** seven foes are 60x60 frames (white_admiral, tear_spawn, cultist_acolyte, claimant_morrow, rat_matriarch, plague_hound, void_sovereign) and the rest 48x48 with feet 0 to 2 px from the bottom. Without a scale rule the 60 px ones read larger than their bosses.
- **Heads:** 85 files in `assets/visuals/heads/`; some are shared by two NPCs on purpose (joss_harrow / sign_painter, keeper_arcane_academy / old_harker, inquisition_auxiliary / inquisition_soldier). 33 old hat-blob heads are left (see `art/pixellab-tower-stage/heads/_report.json`).
- Repo weight, not APK: `docs/ux-shots/` and `docs/art/boards/` hold about 60 MB of Tower screenshots (several 1 MB+ PNGs each).

## Proposals (new items only)

| # | What | Why | Size | Risk | Gens | The player notices |
|---|---|---|---|---|---|---|
| 1 | **Remove `tower/*.png` colour plates** (keep `tower/npc/`), repoint `towerCardStandIn` to a tower_ink or tower_cards file | dead fallback, 200 KB, two looks in one folder | S | low: a test may read the files; Core/UX code line | 0 | nothing; smaller APK |
| 2 | **Merge the hub plates with the fight scenes**: one file per band, hub and fight use the same path (or the hub crops the new stairs scene) | duplicates now; after the stairs swap, the hub is the odd one out | S | low: UX path change | 0 | the hub shows the same staircase as the fights, consistent per band |
| 3 | **Ink-grey stairs look on the six ward and boss plates** (code recolour / same 13-colour palette, no repaint) | the new stairs scenes are cleaner and richer than the 2022-era recolours; align palette and light | M | medium: a recolour can look flat | 0 (code); 6 to 12 if they want repaints in the stairs style | the ward and boss rooms look like part of the same tower |
| 4 | **Foe scale rule**: bake all 21 foe frames to the same 48 px box (the 60 px ones downscaled by 4/5 in code, or UX applies one scale factor) | seven foes bigger than their neighbours by frame size alone | S | low | 0 | bosses and wardens line up on the fight screen |
| 5 | **Finish the 33 old hat-blob heads** by cropping from the existing full characters where they exist | heads still show a blob in the "who fights" and the cards | S to M | low | 0 (crop), 10 per missing character | foe faces recognisable everywhere |
| 6 | **One palette check in a test**: a `qa_` guard that every PNG in `tower_ink`, `tower_cards` and the Part 2 glyphs has only the approved colours | catches a palette slip when a new plate is added | S | none | 0 | nothing; no more stray colours |
| 7 | **Prune Tower screenshots** in `docs/ux-shots/` and old boards (keep the latest per topic) | 60 MB of repo weight | S | none | 0 | nothing (repo only) |
| 8 | **Scale check on event pictures and glyphs**: render at 1x on a 360 px phone for blur (24 px glyphs, 96x64 vignettes) | blurry scaling shows first on small phones | S | none | 0 | crisp tags |

Order of value per effort: 2, 1 and 4 first (all 0 gens, code changes only), then 5, 3 and 6.

## Not proposed

Anything already in flight: the stairs scenes and dice plates, the Part 2 set (foe icons, glyphs, event pictures), the six clan pouches, the Level Up plates, and the clan banner touches. No new characters (brine_jack, tear_spawn) without the user's approval.

## Roguelike checklist: what Art would need for the four gaps (user's frame; daily climbs excluded)

Frame: synergies and builds, pacing and one-more-run, risk and reward, progression without a grind, readability. Art's part is the pictures; the rules stay Core's. Reuse first, new generations last. Costs are first tries; add about 30% for retries.

| Gap | What the player sees | Reuse (0 gens) | New (gens) | Size / risk |
|---|---|---|---|---|
| **1. Synergy cards** (rare, rule-changing, combine) | a card that looks rarer than a normal pick, and shows the two things it joins | the tarot frame `frame_tarot.png` (112x160) recoloured in code to deep red with a gold corner stud and a star pip, so "rare" reads at a glance; the picture is the two existing vignettes (`skill_*`, `spell_*`, `die`, `loot_*`) side by side, with a small link glyph drawn in code between them. No new art per synergy. | optional: 1 cut-paper vignette per synergy family (about 4 to 6 families), 96x64: **4 to 6 gens**. Not needed for a first version. | S for the frame and the pair layout (code), M if the families get their own pictures. Risk: two small vignettes at 96x64 in half-width are tight; a 1x blur check first. |
| **2. Branching door choice** (rest / elite / shop or event, on the floor rail) | three doors with an icon each, readable at 24 px | doors: an arch drawn in code in the five tones; shop = the `merchant` glyph, elite = the `rival` glyph (crossed swords, red), event = the existing `?` seal (`seal_blank`) with a code `?`, "boon" star for a reward door | **rest**: a campfire or bed glyph at 24 px (the only one missing): **2 gens** (1 + 1 retry). Optional: a door emblem set, 3 cut-paper 96x64 vignettes for the door cards: 3 to 4 gens. | S. Risk: elite and the existing rival glyph both use red; keep elite red, give rest teal (a clan tone). |
| **3. Death recap** (what killed you, your build, a hint) | a recap card on the lose plate: the killer's face, the build as a row of small pictures, one line of hint | the ink `tower_lose.png` plate; the killer's portrait from the existing foe icons (21 with the Part 2 six) or the head (`heads/<id>.png`); the build row from the card vignettes and the skill and die icons at 24 px; the hint is text (Narrative's strings). | **a skull or broken-stair glyph** at 24 px (code-drawn, 0 gens) and one recap vignette, "the fall" (a cracked stair with a red cloth), 96x64: **1 to 2 gens**. Optional: a "killed by" frame (code). | S to M. Risk: a recap with many thumbnails needs 24 px icons everywhere; skill icons exist at 24 and 32 px, die and spell vignettes would need a 24 px icon (code crop). |
| **4. Climb length and fight speed** | faster fights, a shorter climb; nothing new to draw | a fast-forward glyph (two chevrons) drawn in code at 24 px | none | S. Art-side check: with a shorter climb the band art (a new staircase every 10 floors) must still change at the same floors; no art change if the bands stay at 1 to 10, 11 to 20, 21 to 30. |

Total for the four gaps: **0 gens for a first version** (everything reused or drawn in code); **about 3 to 4** for the rest glyph and the fall vignette; up to **10 to 12** with a vignette per synergy family and a door emblem set. I recommend the 3 to 4 gens version first.

Readability notes for Art's own area: silhouettes on the fight screen now read on the new stairs scenes (dark cloth, cream emblem); hazards should use red only (the one spot colour), so a synergy or elite door must not add a second red element; clan colours (blue, teal, copper, green, gold) are free for non-hazard markers.
