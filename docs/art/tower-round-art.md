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
