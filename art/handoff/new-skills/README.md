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
