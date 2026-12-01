# Tower blur check and docs screenshot list (Art, 1 Dec 2026)

Docs only, no generations. Items 8 and 7 of `docs/art/tower-round-art.md`.

## 8. Scaling check at 1x on a 360 px phone

Board: `docs/art/boards/tower-scale-check.png` (the 24 px rival glyph, the 16 px leaf and the 96x64 rival vignette at different scale factors, nearest neighbour).

What the code does today (`origin/main`): every Tower image (`tower_tarot_card`, `tower_styled_card`, `tower_event_card`, `tower_backdrop`, `tower_bookmarks`, the ink painters) uses `FilterQuality.none`, so nothing is blurred by smoothing. The risk is the opposite: **uneven pixels at non-integer scales**, where some pixels come out 1 px wide and some 2 px wide (the board shows it at x1.33, x1.5 and x1.67; x1, x2 and x3 are clean).

- **Vignettes (96x64)** are drawn with `BoxFit.cover` in a flexible slot (`Expanded(flex: 9)`) in `tower_tarot_card.dart` (line 223) and `tower_styled_card.dart` (line 181). The slot size follows the card, so the scale is almost never a whole number, and `cover` also crops the edges. **Check:** at 360 px wide the picture is in a fractional scale and shows uneven pixels (same for the new `event_*`, the loot, gamble and pouch vignettes). **Fix (UX, S):** snap the slot to a whole multiple of 96x64 (192x128, 2x) and centre it, or draw the picture at the largest whole scale that fits and fill the rest with the card colour.
- **Glyphs:** `tower_bookmarks.dart` (line 91) draws at `IconSize.s32`. The new Part 2 glyphs come in 24 px and 32 px: **use the 32 px files at `s32`, not the 24 px files at `s32`** (that would be x1.33, uneven). 24 px glyphs are clean at 24 or 48.
- **Plates (360x640 scenes, 360x200 dice):** shown at `BoxFit.cover`; clean at 1x on a 360 px phone; on a 412 px phone the scale is x1.14 and uneven. These plates are 2x blow-ups of 180x320 art, so a coarse 2 px grid stays visible but even only at x1 and x2. **Fix (UX, M):** for wider phones, letterbox at x1 (or crop to the centre) instead of stretching.
- **Particles (leaves, petals, ember, 8 to 16 px):** drawn rotated in code, which is expected to look jagged; draw at whole scales (x2, x3) and keep rotation steps to 45 degrees or accept the roughness. Fog strip: two copies at x1 or x2, scrolled by whole pixels.
- **Foe frames (48 and 60 px):** `InkFigure` uses `FilterQuality.none`; the scale rule proposed as item 4 would also make them even (whole scale only).

Summary: no blur from smoothing; the issue is uneven pixels from non-integer scales on the vignette slot and (on wider phones) the plates. Cost: 0 gens, UX code (S to M).

## 7. Tower screenshots in docs/ (about 66 MB), by owner, nothing deleted

Rule of thumb: keep the newest folder of each topic (the latest build's shots and the latest L3 or playthrough record), the rest can go. Sizes from `origin/main`. I did not delete anything; the Manager asks each owner.

### UX (`docs/ux-shots/`, 41.9 MB)
| Folder | Size | Files | Verdict |
|---|---|---|---|
| `docs/ux-shots/tower-night` | 4.31 MB | 4 | can go |
| `docs/ux-shots/tower-npcs` | 3.34 MB | 15 | can go |
| `docs/ux-shots/tower` | 3.16 MB | 25 | can go |
| `docs/ux-shots/tower-ink-pr3` | 2.94 MB | 12 | can go |
| `docs/ux-shots/tower-stores` | 2.51 MB | 16 | can go |
| `docs/ux-shots/tower-ink-pr2` | 2.14 MB | 20 | can go |
| `docs/ux-shots/fight-plates` | 1.67 MB | 4 | can go |
| `docs/ux-shots/tower-shortcut` | 1.67 MB | 12 | can go |
| `docs/ux-shots/tower-ink-pr1` | 1.46 MB | 11 | can go |
| `docs/ux-shots/tower-backdrop` | 1.38 MB | 12 | can go |
| `docs/ux-shots/tower-peaceful-mock` | 1.31 MB | 10 | keep (latest of its topic) |
| `docs/ux-shots/round-tower-art` | 1.26 MB | 7 | can go |
| `docs/ux-shots/round-anomalies` | 1.24 MB | 1 | can go |
| `docs/ux-shots/tower-stair-step` | 1.23 MB | 8 | can go |
| `docs/ux-shots/tower-coins-build` | 1.2 MB | 3 | can go |
| `docs/ux-shots/round-fog` | 1.09 MB | 4 | can go |
| `docs/ux-shots/tower-parley` | 1.02 MB | 6 | can go |
| `docs/ux-shots/tower-polish` | 1.01 MB | 6 | can go |
| `docs/ux-shots/frames-tower` | 1.0 MB | 15 | can go |
| `docs/ux-shots/solid-dice` | 0.99 MB | 2 | can go |
| `docs/ux-shots/tower-ink-pr4` | 0.85 MB | 10 | keep (latest of its topic) |
| `docs/ux-shots/tower-bookmarks` | 0.84 MB | 8 | can go |
| `docs/ux-shots/tower-cards-tarot` | 0.78 MB | 15 | keep (latest of its topic) |
| `docs/ux-shots/tower-heat-build` | 0.68 MB | 3 | can go |
| `docs/ux-shots/dice-throw-v2` | 0.67 MB | 2 | can go |
| `docs/ux-shots/round-tower-set` | 0.56 MB | 5 | can go |
| `docs/ux-shots/tower-rough` | 0.44 MB | 4 | can go |
| `docs/ux-shots/chips` | 0.36 MB | 6 | can go |
| `docs/ux-shots/tower-event-cards-real` | 0.35 MB | 3 | can go |
| `docs/ux-shots/tower-decorations` | 0.35 MB | 4 | can go |
| `docs/ux-shots/loading-built` | 0.11 MB | 6 | can go |

Superseded series to drop first: `tower-ink-pr1`, `tower-ink-pr2`, `tower-ink-pr3` (replaced by pr4), `tower-night` (four 1 MB shots), `round-*` before-and-after folders, `tower-rough`, `tower-stores`, `tower-stair-step`, `solid-dice`, `dice-throw-v2`.

### Core (`docs/simulation/`, 15.5 MB)
| Folder | Size | Files | Verdict |
|---|---|---|---|
| `docs/simulation/tower-build-2.4.0` | 13.69 MB | 104 | can go |
| `docs/simulation/tower-clan-offers` | 0.88 MB | 4 | can go |
| `docs/simulation/tower-oath-floor15` | 0.44 MB | 2 | can go |
| `docs/simulation/tower-fight-begun` | 0.29 MB | 2 | can go |
| `docs/simulation/difficulty-review-1.914` | 0.05 MB | 4 | can go |
| `docs/simulation/tower-levelup-loot.md` | 0.03 MB | 1 | can go |
| `docs/simulation/tower-briefs-6-7-8-spec.md` | 0.03 MB | 1 | can go |
| `docs/simulation/tower-roguelike-briefs.md` | 0.02 MB | 1 | can go |
| `docs/simulation/tower-coins.md` | 0.02 MB | 1 | can go |
| `docs/simulation/tower-early-floors.md` | 0.02 MB | 1 | can go |
| `docs/simulation/tower-clan-offers.md` | 0.02 MB | 1 | can go |
| `docs/simulation/tower-difficulty-survival.md` | 0.01 MB | 1 | can go |
| `docs/simulation/tower-heat.md` | 0.01 MB | 1 | can go |
| `docs/simulation/tower-race-trim.md` | 0.01 MB | 1 | can go |
| `docs/simulation/tower-cleric-retune.md` | 0.01 MB | 1 | can go |
| `docs/simulation/tower-oath-floor15.md` | 0.0 MB | 1 | can go |
| `docs/simulation/tower-check-plumbing.md` | 0.0 MB | 1 | can go |

`tower-build-2.4.0` is 13.7 MB in 104 files: most is per-run shots; keep the summary and one set.

### QA (`docs/qa/`, 3.8 MB)
| Folder | Size | Files | Verdict |
|---|---|---|---|
| `docs/qa/l3-1.888.0` | 1.1 MB | 37 | can go |
| `docs/qa/hand-test-1.863` | 0.63 MB | 15 | can go |
| `docs/qa/playthrough-1.906` | 0.59 MB | 8 | can go |
| `docs/qa/tower-1.1009` | 0.43 MB | 2 | can go |
| `docs/qa/tower-2.6.0` | 0.42 MB | 2 | can go |
| `docs/qa/l3-2.1.1` | 0.36 MB | 6 | keep (latest of its topic) |
| `docs/qa/tower-1.920` | 0.13 MB | 3 | can go |
| `docs/qa/tower-pouch-sweep-2.10.62` | 0.03 MB | 2 | can go |
| `docs/qa/tower-sweep-2.10.56` | 0.03 MB | 2 | can go |
| `docs/qa/tower-sweep-2.10.54` | 0.02 MB | 2 | can go |
| `docs/qa/tower-sweep-2.10.54.md` | 0.01 MB | 1 | can go |
| `docs/qa/tower-pouch-sweep-2.10.62.md` | 0.01 MB | 1 | can go |
| `docs/qa/tower-balance.md` | 0.01 MB | 1 | can go |
| `docs/qa/tower-1.961` | 0.01 MB | 2 | can go |
| `docs/qa/tower-1.963` | 0.01 MB | 2 | can go |
| `docs/qa/tower-sweep-2.10.56.md` | 0.01 MB | 1 | can go |
| `docs/qa/tower-1.944` | 0.01 MB | 2 | can go |
| `docs/qa/tower-1.922` | 0.01 MB | 1 | can go |
| `docs/qa/tower-1.944.md` | 0.0 MB | 1 | can go |
| `docs/qa/tower-real-fight-2.8.1.md` | 0.0 MB | 1 | can go |
| `docs/qa/tower-1.920.md` | 0.0 MB | 1 | can go |
| `docs/qa/tower-real-fight-sample.md` | 0.0 MB | 1 | can go |
| `docs/qa/tower-2.6.0.md` | 0.0 MB | 1 | can go |
| `docs/qa/tower-1.963.md` | 0.0 MB | 1 | can go |
| `docs/qa/tower-sweep-2.10.55-addendum.md` | 0.0 MB | 1 | can go |
| `docs/qa/tower-real-vs-bot-1.914.md` | 0.0 MB | 1 | can go |
| `docs/qa/tower-1.961.md` | 0.0 MB | 1 | can go |
| `docs/qa/tower-1.1009.md` | 0.0 MB | 1 | can go |
| `docs/qa/tower-balance-notes.md` | 0.0 MB | 1 | can go |
| `docs/qa/tower-1.922.md` | 0.0 MB | 1 | can go |

### Maps (`docs/maps/`, 1.9 MB)
| Folder | Size | Files | Verdict |
|---|---|---|---|
| `docs/maps/tower` | 1.92 MB | 11 | can go |

### Art (`docs/art/boards`, 2.3 MB in the Tower files)
My own boards: `tower-peaceful-floors`, `backgrounds-round3-tower` and `-2x` (1.8 MB between them) are the old colour plates and can go; Removed on 1 Dec 2026 with the Manager's OK (they stay in git history). The newer boards (stairs, clans, weather) stay.

## Outcome (1 Dec 2026)
UX measured the items. The vignettes sit in the tilted fan, so they cannot be pixel-aligned at any slot size. The plates scale by height (cover, x1.22 to x1.34 on every phone), so a x1 letterbox would leave 140 px bars. The glyphs already use the 32 px files. No blur fix is built; only the ward and boss B swap ships. The findings above stay as a record; the fixes proposed are withdrawn.
