# New skills: pieces (PixelLab where drawn, by hand where small or derived)
Sheet: `new_skills_pieces_sheet_x3_cream_and_dark.png`. 12 of the 30-generation cap used (balance 1247 -> 1235): arrow 1; saint sword, light grave blade, brush, ink stroke, huge hammer, fire tile, fire burst 7; retries: brush 2, fire tile 2.
| file | size | how |
|---|---|---|
| rain_of_arrows/arrow_fall.png | 8x28 | by hand (too small for the tool); arrow_a.png (24x64, PixelLab) kept as a bigger alternative |
| pillar_of_fire/pillar_fire_mid_4f.png | 4 x 32x16 | PixelLab flame wall (32x32), 16 rows made a palindrome so top = bottom (seamless), 4 frames = the tile rolled 4 rows each (flames rise) |
| pillar_of_fire/pillar_fire_base_4f.png | 4 x 56x40 | PixelLab burst, 3 more frames flickered by hand |
| saint_sword/holy_sword.png | 48x144 | PixelLab, flipped so the tip points down |
| saint_sword/light_grave.png | 14x44 | by hand (pointed shaft, white core, dark-gold outline) |
| ink_of_death/brush_huge.png | 28x110 | PixelLab (second try), cropped |
| ink_of_death/ink_stroke.png | 120x22 | PixelLab, cropped |
| berserkers_hammer/hammer_huge.png | 96x128 | PixelLab, flipped so the head is at the bottom |
| berserkers_hammer/hammer_small.png | 16x24 | by hand, head down, reads at 1x-4x |
Scripts: `art/pixellab-newskills/gen.py`, `post.py`; raw downloads in `art/pixellab-newskills/raw/`. Palette: PixelLab forced Apollo for the generated ones; by-hand ones use Apollo tones only.

## Round 2 (Manager's changes), 16 of 30 generations used (balance 1247 -> 1231)
Kept: huge hammer, sword of light, fire burst. New: `pillar_of_fire/pillar_fire_col_4f.png` (4 frames of 40x154, PixelLab pillar of fire with a white-gold core, ragged orange edges, flicker by hand), `ink_of_death/brush_fude.png` (48x140: PixelLab straight bamboo handle and string loop, the ink-soaked pointed tip drawn by hand, black only, pale edge), `ink_of_death/ink_stroke.png` (black, thick wet start with a sheen, dry end, drops, 1 px cream paper edge; recoloured by hand from the PixelLab stroke), `saint_sword/light_rays_3.png` + `light_ray_1..3.png` (heights 30/44/58, thin, dithered fade upward, glowing foot; by hand), `rain_of_arrows/arrow_fall.png` (10x36, feathers, pale edge; by hand), `berserkers_hammer/hammer_16x24 / 24x36 / 36x52 / 52x72.png` (from the huge one by area resample, snapped to its own iron colours, hard alpha, 1 px ink; by hand), `hammer_huge_head_up.png` (exact half-turn of the huge one, no resampling), `hammer_huge_45deg.png` (nearest rotation, spurs removed; rough, to be checked). The hammer's "down on its face" angle is the huge file as drawn (head down).
Sheet with a real foe (inquisition warden, 48 px sprite) at the same x2 scale: `new_skills_pieces_sheet2_x2_dark_and_cream_with_foe.png`. Scripts: `art/pixellab-newskills/gen.py`, `post.py`, `post2.py`.

## Round 3 (UX-2's final list), still 16 of 30 generations (nothing bought this round)
- `rain_of_arrows/arrow_fall.png` 6x40 (feathers on top, tip down). `saint_sword/light_grave_a/b/c.png` 8 px wide, 22/32/44 tall (dithered fade at the point, white core, glowing foot). `pillar_of_fire/pillar_fire_mid_40x16_4f.png` (tile from the pillar's middle; honest: reads as bow-ties because it is mirrored to be seamless; use `pillar_fire_col_4f.png` 40x154 as one piece if the tile looks wrong) + `pillar_fire_base_4f.png`.
- `ink_of_death/brush_huge.png` 44x160 slanted (bamboo handle top right, black tip bottom left; the black tip shows by its cream edge), `ink_stroke.png` 140x30 (thick black, wave, dry broken end, drops, cream edge).
- Hammers in `berserkers_hammer/angles/`: `hammer_16/24/36/52_a0..a2.png` (-20, 45, 90: each size drawn as its own sprite, head up, then posed by whole-pixel geometry; 90 is a lossless quarter turn) and `hammer_96_a0..a3.png` (-20, 30, 65, 90, from the huge drawing, nearest rotation + spur cleanup, so a0..a2 have some stair steps). Pivot = canvas centre (see PIVOT.txt). The smalls are simple (flat steel head, wood handle): tell me if they need more detail.
Sheet: `new_skills_pieces_sheet3_x2_dark_and_cream_with_foe.png`. Script `art/pixellab-newskills/post3.py`.

## Round 4 (user: "more an abstract sword of light", "a real straight pillar with fire spiraling around"), 18 of 30 generations used (balance 1247 -> 1229)
- Two PixelLab tries of the sword of light (lineless prompts) came back as flat cream bars; the sword is therefore drawn by hand: `saint_sword/holy_sword_light_A.png` (48x144, tip down: a long tapering blade of white light, a plain cross of light as the guard, gold glow breaking into loose pixels, no outline, no metal) and `_B.png` (slimmer blade). The older `holy_sword.png` stays for comparison.
- `pillar_of_fire/pillar_fire_spiral_8f.png`: 8 frames of 40x32 (period 32 rows, repeat vertically): a straight column 26 wide with clean vertical edges and a white-gold core, two ribbons of orange-red flame spiralling round it (in front, then behind), the pattern climbs 4 rows a frame so it loops; `pillar_fire_spiral_preview_40x160_x4.png` shows 5 tiles stacked. `pillar_fire_base_matched_4f.png`: the burst with the column's bottom entering its top (same width). By hand, no generation for the spiral.
- Also (round 3 fixes): 45 degree hammers cleaned (smalls drawn by exact geometry, huge by 6x rotation + block majority; `hammer_96_45.png`); the cream edge of the brush and the ink stroke is now broken and duller (paper edge, not a sticker).
Sheet: `new_skills_pieces_sheet4_x2_dark_with_foe.png`. Script `art/pixellab-newskills/post4.py`.

## Round 5 (21 of 30 generations used: 3 PixelLab looks for the pillar, balance 1247 -> 1226)
- `pillar_of_fire/pillar_fire_spiral2_8f.png` (8 frames of 48x80, vertical period 80, repeats up to the top of the screen) + `pillar_fire_spiral2_x4.gif` (two tiles stacked, x4, dark street): a straight white-gold column 17 wide, ONE broad flame ribbon (13 px) coiling round it, one turn per 80 px, the back part darker and hidden by the column, bare column between the turns, ragged licks standing out up to ~11 px each side where it turns; total width 48. PixelLab tries ("a straight vertical beam of white-gold fire with two thick ribbons...") gave a column with a coiling red ribbon as the look reference; the loop is drawn by hand. Raw tries in `art/pixellab-newskills/raw/pillar_spiral*`.
- Brush: stray ticks gone, tip inside the canvas, edge softened: `ink_of_death/brush_huge.png` (44x160, ~7 degrees) and `brush_huge_tilt20.png` (96x160, tilted 20 degrees, handle leaning right, tip lower left).
- Hammers: the small ones are again round 2's drawings (the huge one's dark iron head, wrapped handle), turned head up and posed at -20/45/90 (`angles/hammer_16/24/36/52_a0..a2.png`); huge at -20/30/65/90 and 45 (`hammer_96_*.png`) cleaned with a 3x3 majority on the outline to remove stair steps.
Script `art/pixellab-newskills/post5.py`.

## Round 6 (by hand, no generation; still 21 of 30)
- `pillar_of_fire/pillar_fire_spiral3_8f.png` (8 frames of 48x80, period 80) + `pillar_fire_spiral3_x4.gif`: the coil is now fire: deep orange-red with a yellow heart streak, tongues of flame 4-10 px along its upper edge bending up and back and changing every frame, a ragged lower edge, curved flames licking outward and up at the turns, dark-red flames (not a flat band) on the part behind, loose embers rising, and the column has a soft vertical shimmer instead of dots. (spiral2 kept for comparison.)
- Brush at 20 degrees: the tip is redrawn long and pointed (50 px) and the rotation keeps thin parts: `ink_of_death/brush_huge_tilt20.png` and `brush_huge.png`.
Scripts: `art/pixellab-newskills/post5.py`, `post6.py`.

## Round 7: the coil burns (heat-field simulation, by hand, no generation; still 21 of 30)
`pillar_of_fire/pillar_fire_spiral4_8f.png` (8 frames of 48x80, period 80) + `pillar_fire_spiral4_x4.gif` + `pillar_fire_spiral4_x2.gif` (the game's real size): a classic pixel fire (heat field) whose source is the helix: front half and back half in two fields on a vertically wrapping 80 px canvas, heat rises 1 px a step with a random sideways drift (-1/0/+1, coarse 2x2 noise), cools 6-11 a step (tongues ~10-16 px), heat mapped to 5 flat colours (dark red, red-orange, orange, yellow, near white) with no dithering, nothing below the threshold, isolated pixels removed; the back field in darker reds, hidden by the column; the column (soft shimmer) is the round 6 one. The noise is periodic over the 160 sub-steps of a cycle (20 per frame, 8 frames), 3 warm-up cycles, the 4th kept: a check run for one more cycle gives the identical state (exact loop). Script `art/pixellab-newskills/post7.py`.

## Round 8: same simulation, "5" files (`pillar_of_fire/pillar_fire_spiral5_8f.png` 8 frames of 64x80, `_x4.gif`, `_x2.gif`)
Helix radius 17 (+4 each side), canvas 64 wide, heat smoothed over 3 cells each step, smooth value noise on a 4 px lattice that rises at half the flames' speed (drift -1/0/+1), cooling 4-8 a step (tongues ~14-20 px), source 3-7 px thick along the helix changing frame to frame and wobbling 1 px, red-orange body with a 2 px yellow heart, clusters under 4 px removed except a few embers, no isolated speckle. Exact loop (one more cycle reproduces the state). Script `art/pixellab-newskills/post8.py`.

## Round 9: ink stroke v3 (by hand, 120x44, ~15 degrees rising to the right; no generation, still 21 of 30)
`ink_of_death/ink_stroke.png`: one brush stroke: a pointed, lighter landing that swells (thick middle), hair streaks (thin gaps along the stroke, more and more toward the end), the dry end splitting into bristle tails of different lengths, thrown splashes, black with a soft broken cream edge (two paper tones). Previous club-like version kept as `ink_stroke_prev_club.png`; x4 previews on dark and cream. Script `art/pixellab-newskills/post9.py`.

## Round 10: pillar "6" = spiral4's own noise and cooling + from 5: radius 17, 64 wide, red-orange body with a yellow heart, 3-7 px source with 1 px wobble; only single pixels dropped; drift mostly 0 (flames rise straight)
`pillar_of_fire/pillar_fire_spiral6_8f.png` (64x80, 8 frames), `_x4.gif`, `_x2.gif`; side-by-side `compare_spiral4_6_5_x3.png` (left 4, middle 6, right 5). Exact loop. Script `art/pixellab-newskills/post10.py`. spiral5 (smooth noise) read as a thorny vine and is not used.

## Round 11: ink stroke v4, from the FIRST PixelLab stroke (no new generation, still 21 of 30)
`ink_of_death/ink_stroke.png` 120x44: the round 1 PixelLab brush mark, violet recoloured to black and dark grey, its torn dry end kept and lengthened (14 columns, thinning), sheared ~13 degrees column by column (lossless, no rotation), NO outline: a cream light on the lower edge only, cream in the gaps of the dry end, splashes = solid black dots with one cream pixel below. Previews `ink_stroke_x5_on_dark.png`, `_on_cream.png`; earlier versions `ink_stroke_prev_v3.png`, `ink_stroke_prev_club.png`. Script `art/pixellab-newskills/post11.py`.

## Round 12: no halo (the user: "No halo on the brush or the ink please"), by hand, no purchase (still 21 of 30)
`ink_of_death/brush_huge_tilt20.png` and `brush_huge.png`: no cream edge; the handle keeps a dark brown outline, the wet tip is black with a small dark blue-grey sheen inside it. `ink_stroke.png`: no cream lower edge, no cream in the gaps (transparent), no cream pixel under the splashes; a few dark grey sheen pixels in the wet part. Same sizes and places. Previews `_x5_on_dark/cream.png`, `brush_tilt20_x3_on_dark/cream.png`. Script `art/pixellab-newskills/post12.py` (run after post11/post5).

## Round 13: sword planted + crosses of light (by hand, no generation; still 21 of 30)
`saint_sword/holy_sword_planted.png` (48x127: holy_sword_light_A with the last 14 px of the blade gone below the ground, the end dithered away), `sword_ground_glow_3f.png` (3 frames of 40x10: a short glowing pool/crack at the entry), `light_cross_1/2/3.png` (14x26, 18x34, 22x42: abstract grave crosses made only of light, white core, gold glow breaking into loose pixels, no outline, short upper arm, foot fading into the ground, two lean by a hair) + `light_crosses_3.png`. Replace `light_rays_3`/`light_grave_*`. Sheet `sword_planted_and_crosses_sheet_x2_dark_with_foe.png` (beside a real 48 px foe, x2). Script `art/pixellab-newskills/post13.py`.
