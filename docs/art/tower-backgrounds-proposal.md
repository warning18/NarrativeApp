# Tower backgrounds, props and the Blame!-like change of scale: proposal (picture first, no gens spent)

Board: `docs/art/boards/tower-backgrounds-scale.png` (the stage contract on today's band 1, and the 15 backgrounds as ceiling height in hero heights). Original designs only; the mood reference is "from small stairwells to rooms too large to see across", not any picture of that work.

## 1. What exists today, and what is missing or repeated
- **Floor bands** (`assets/visuals/tower_ink/tower_band1..3.png`, 360x640, the ink recolour of 180x320 PixelLab plates, one-point frontal view, floor in the lower fifth): a spiral stair in a stone shaft (1-10), an arched hall with a red runner (11-20), an open battlement and a straight outdoor flight (21-30). The fight scenes (`fight_band*_scene.png`) are the same three pictures. Wardens (5, 15, 25), bosses (10, 20, 30), win, lose, shop, parley, bargain: one each, all *a round stone tower room*.
- Other assets: the doors (`tower_doors`), the Green Descent's six plates (`descent_*`), the seated heroes (64x64) and the bonfire loop (`art/pixellab-bonfire/final`, 64x64 still, 512x64 loop), `pixel_fx/campfire.png` (18 px).
- **Repeated:** every band is a castle tower: one stair, one banner, one scale (a few hero heights). Three plates for thirty floors; the same picture under the fight, the floor and the camp.
- **Missing:** any sense of scale growing with the climb; any space that is not a tower room (no pipes, cables, shafts, galleries, bridges); stairs as a motif (one spiral, one flight, nothing broken, no ladder, no bridge); props that can be layered (everything is baked into a plate); bonfire dressing (the bonfire sits bare on the floor).

## 2. The stage contract (corrected by UX-2 from `tower_bonfire.dart` and `fight_tower_panels.dart`)
All numbers on the 180x320 grid (double them for the 360x640 plate). Sprites are drawn x2 on the plate (the walking hero x2.3), so "never rescaled" holds only on the 180x320 grid.
- **Feet line: row about 301** on bands 1 and 2 (0.94 x 320), about 298 on band 3, 305 on the merchants' floors. Row 236 is the TOP of the figures (seated hero about 60 tall; the foe's banner about 65 tall).
- **Clear strip: y 236-305 across the FULL width (x 0-180)**, flat, nothing crossing the feet line: the hero walks in from off-screen left along it and walks off right when the fight starts. The right 43 px (x 137-180) of the strip is the foe's banner.
- **Fire centre** x 122 (band 1) / 113 (bands 2-3); **seated hero** x 68 / 59. Market floors: fire 90, hero 46, merchants 130 and 162.
- **Fights reuse the plate cropped into two wide panels:** the foe's panel shows the scene's MIDDLE, the hero's its FLOOR, each about 360-390 wide by 122-184 tall (2:1 to 3:1), sprites' feet about 22 px above the panel bottom. So every background must also read as an **uncluttered wide middle strip** and a **wide floor strip**.
- **UI:** the lower veil is 0.58 (0.7 on band 3) over the plate; a darker lower margin is allowed, not required. Each new plate needs a one-line `towerBandGround` entry (UX-2's code; floor centre today 0.55 band 1, 0.5 others): I give the floor centre per plate in the hand-off.
- **Camera and palette:** frontal one-point view as today; painted in Apollo, recoloured to the Tower's 17 ink colours as the band plates were (v1.1004), red `A53030` for banners and warm light only.
- **Check on every plate (code, before the user picks):** the composite of the bonfire (fire x 122, feet 301), the seated hero (x 68) and the foe banner zone (x 137-180), plus the two fight crops (middle strip, floor strip) at 2:1 and 3:1.

## 3. Fifteen backgrounds (180x320, 1 gen a try; floor band = which Tower floors they suit)
Scale is the ceiling height in hero heights (what the user sees: how much of the room is cut off by the top of the picture).

| # | Name | Floors | Scale | Key elements |
|---|---|---|---|---|
| 1 | Lamp-Stitch Corridor | 1-10 | tight, 3 | low vaulted corridor, one hanging lantern per bay, pipes along the ceiling, a door at the far end |
| 2 | Ladder Well | 1-10 | shaft, 12 | narrow square shaft, iron rungs up one wall, stacked landings glimpsed above, a dripping pipe |
| 3 | Switchback Stair | 1-10 | stairwell, 8 | zigzag flights in a square shaft, light from a slit, banner on a rail |
| 4 | Weeping Cistern Landing | 1-10 | stairwell, 5 | a flooded landing, the stair going into black water, a drip, a floating lantern |
| 5 | Ration Gallery | 1-10 | tight, 3 | low vault with shelves, crates and hanging sacks, a cart |
| 6 | Ribbed Hall | 11-20 | hall, 10 | tall stone ribs, small high windows, the red runner of today's band 2 moved aside |
| 7 | Cable Nave | 11-20 | hall, 14 | a long nave, thick cables hanging like vines from the dark ceiling, a lit window row |
| 8 | Bridge-Stair Gallery | 11-20 | vast hall, 25 | a wide drop crossed by a stair-bridge, rails, the far side half in haze |
| 9 | Lantern Well | 11-20 | vast, 60 | a round shaft, a spiral stair on the wall, ring after ring of small lit windows, no top |
| 10 | Dry Fountain Court | 11-20 | vast, 30 | an inner court, a dead fountain, balconies stacked up three sides |
| 11 | Column Forest | 21-30 | huge, 80 | colossal columns receding, the ceiling lost in fog, a tiny lit door at the base of one |
| 12 | Endless Flight | 21-30 | huge, 150 | one enormous flight rising into haze, rails the height of the hero, landings far apart |
| 13 | Pipe Cathedral | 21-30 | huge, 200 | walls of pipes and valves rising out of sight, small lit windows, a catwalk |
| 14 | The Open Shaft | 21-30 | impossible, 500 | a vertical void, stair fragments and platforms hanging in it, lit windows far above and below |
| 15 | The Seam | 21-30 (and the crown) | void, 1000+ | a blank vast wall with one line of light running down it and tiny stairs along it; mood of the Tear, no figures, no gods, no living Titans |
Each keeps the full-width strip y 236-305 clear (feet line 301) and reads as a calm wide middle and floor; the key elements sit above row 236 or well off the feet line. Mood only for the progression (small to impossible); every composition above is ours.

## 4. Separate props, layered on any background or the bonfire screen
Transparent PNGs, Apollo, hard alpha, drawn at the same pixel scale as the heroes unless marked "background".
- **Staircases (8):** spiral (64x96), broken flight with a gap (96x64), endless flight into haze (background, 180x160), ladder (24x96), stair-bridge (background, 180x64), a straight flight with a landing (96x96), a hanging stair on chains (64x96), a stair that ends in the ceiling (64x96).
- **Bonfire dressing (8):** bedrolls (32x16), a cairn (24x32), a torn banner on a pole (24x64), a small shrine niche (32x48), a standing brazier (24x40), a kettle on a tripod (24x24), a stack of crates and a lantern (32x32), a coiled rope and boots (24x16).
- **Background silhouettes for depth (6, 180x320 or 180x160, dark-only, 3 tones):** pipes, hanging cables, colossal columns, rows of distant lit windows (with a flicker variant by code), a catwalk, a chain.

## 5. Cost (PixelLab; 1 gen per try; I have 41 left, enough for the test batch only)
| Item | Count | Gens | Cap |
|---|---|---|---|
| Backgrounds (2 seeds each, pixen 180x320) | 15 | 30 | 36 |
| Staircases (a still, one re-draw each) | 8 | 16 | 18 |
| Bonfire dressing | 8 | 10 | 12 |
| Background silhouettes (2 tries) | 6 | 12 | 14 |
| **All** | 37 | **about 68** | **80** |
Per the CLAUDE.md rule the full set needs your OK; it also needs about 30 gens more than my balance (top-up on your side).

### Small test batch I would start with: about 18, cap 20
- 2 backgrounds of opposite scale: **#1 Lamp-Stitch Corridor** and **#14 The Open Shaft**, 3 tries each = 6.
- 3 stairs: **spiral**, **broken flight**, **stair-bridge**, 2 each = 6.
- 2 background silhouettes (**pipes**, **distant lit windows**), 2 each = 4.
- 2 bonfire dressings (**bedrolls**, **cairn**), 1 each = 2.
Output: one board with the two backgrounds under the code composite (fire, seated hero, foe banner zone, middle and floor crops), then each prop layered on both. Nothing is wired; hand-offs go to UX-2 through the Manager.
Leaves 21 of the 41.
