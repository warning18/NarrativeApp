# Weather particle trial (1 Dec 2026): PixelLab sprites to compare with the code-drawn weather

Board: `docs/art/boards/weather-particles.png`. GIFs: `art/pixellab-particles/final/leaf_flutter.gif`, `smoke_rise.gif` (x6). Nothing is handed to UX until the user picks.

**Method and cost: 11 gens.** `create_image_pixen` for the 9 stills (1 gen each, 8–32 px, transparent, black outline), `animate_image` for the two animations (8 frames each on a padded 64x64 canvas, 1 gen each, then cropped). All snapped to the Apollo palette; the fog strip keeps four alpha levels. A first run of the script crashed on a name clash after the first call: that call was the leaf (kept, its job recovered from the gallery), so no gen was wasted. Scripts: `art/pixellab-particles/gen.py`, `anim.py`, `post.py`; raw in `art/pixellab-particles/raw/`.

## Files (`art/pixellab-particles/final/`)

| File | Size | What | How UX would use it |
|---|---|---|---|
| `leaf1.png`, `leaf2.png`, `leaf3.png` | 16x13, 16x15, 12x12 | maple (orange), oak (gold), birch (rust) autumn leaves | a falling-leaf painter: pick one of three per particle, rotate and sway in code (sin drift, rotation 0 to 360 over its fall), scale 1x or 2x; tint per season by a colour multiply (spring: shift to green; autumn: as drawn) |
| `leaf_flutter_sheet.png` + `leaf_flutter_0..8.png` + `.gif` | 19x19 x 9 frames | an animated maple leaf, turning as it falls | play the 9 frames at about 8 fps as the leaf falls; the motion is a slow turn, so it mostly saves the code rotation for the hero leaf; the 3 stills plus code rotation are enough for crowds |
| `smoke_rise_sheet.png` (`smoke_rise_0..8.png`, `.gif`) | 34x34 x 9 frames | a grey smoke puff that swells, then breaks up and shrinks | spawn at a chimney or a fire, move up in code, play the 9 frames once, and fade alpha 1 to 0 over the last 4 frames (the frames shrink but do not fade); tint warm (brown) for a fire, blue-grey for a night |
| `smoke.png` | 32x32 | the still puff (frame 0 alike) | reuse as a static puff in code with scale and alpha |
| `fog_strip.png` | 84x32, tileable | a soft horizontal wisp, four alpha levels, pale grey | draw 2 to 3 copies side by side, scroll slowly (4 to 8 px/s) and let two layers pass at different speeds and alphas; tile seam is blended; tint cool or warm in code |
| `ember.png` | 8x8 | an orange spark with a bright core | rises and fades; 6 to 12 on screen; the scale of 1x or 2x |
| `snow.png` | 31x32 | a big snowflake and a small one | cut into two sprites (the small one at the right) or use as is; spin slowly; keep code-drawn dots for the background layer, use this for a few near flakes |
| `petal.png` | 10x10 | a pink petal | like the leaves, fall and rotate; tint for other seasons (white blossom) |
| `rain.png` | 12x18 | a raindrop streak with a splash ring below | cut into the streak (top) and the splash (bottom 6 rows); the splash plays as a 2 to 3 frame code scale-and-fade on landing |

## Verdict
Good: the leaves, the ember, the snowflake, the fog strip and the smoke read as the same pixel art as the rest of the game (Apollo colours, black outline). Weak: the PixelLab animation of the leaf is only a gentle turn (code rotation does the same), and the smoke frames shrink rather than fade. Honest comparison with the code-drawn weather: the stills are better than plain dots and rectangles for leaves, petals and embers; for rain, snow crowds and fog layers the code remains the right tool, with these sprites as the near-field accents. Cost to extend (if wanted): 4 gens for 4 more leaf variants, 1 gen per extra particle.

## Accent set and spring set (1 Dec 2026)
The user chose the accents: the 3 autumn leaves, the petal, the ember and the fog strip (rain, snow and smoke stay in code; the smoke sprite and the big snowflake are not used). Handed to UX: `art/pixellab-particles/handoff/` (leaf1, leaf2, leaf3, petal, ember, fog_strip), with this note.
The user also asked for cherry blossom: 3 gens (seed 111): `sakura2` (11x11), `sakura3` (14x12), `blossom` (14x14, five petals), pink in the Apollo palette, kept in `art/pixellab-particles/hold/` until the user picks. Board: `docs/art/boards/weather-accents.png`. Total for the weather work: 14 gens.

## Wider leaf set and the spring set handed over (1 Dec 2026)
The user keeps all three sakura pieces: handed to UX (`handoff/sakura2.png`, `sakura3.png`, `blossom.png`, spring).
More leaves, 10 gens (seed 121, cap 10): board `docs/art/boards/leaves-all.png`. All in `art/pixellab-particles/handoff/`, transparent, Apollo palette, ink outline:

| File | Size | Season | What |
|---|---|---|---|
| `leaf1`, `leaf2`, `leaf3` | 16x13, 16x15, 12x12 | autumn | maple (orange-red), oak (gold), birch (rust) |
| `a_ginkgo` | 16x16 | autumn | golden ginkgo fan |
| `a_elm` | 16x16 | autumn | brown and orange elm (reads as a round toothed leaf) |
| `a_willow` | 14x16 | autumn | a willow twig with long leaves, yellow-green and ochre (a twig, not a single leaf) |
| `a_aspen` | 10x12 | autumn | small round yellow aspen leaf |
| `a_curled` | 10x10 | autumn | dry curled brown leaf |
| `s_fresh` | 8x10 | spring, summer | fresh green leaf |
| `s_pair` | 14x14 | spring, summer | two green leaves on a twig |
| `s_samara` | 10x10 | spring, summer | a seed with one papery wing, pale green and tan |
| `petal`, `sakura2`, `sakura3`, `blossom` | 10x10, 11x11, 14x12, 14x14 | spring | pink petals and a five-petal blossom |
| `w_holly` | 16x16 | winter | dark spiky holly-like leaf |
| `w_pine` | 16x16 | winter | pine needle twig |
Use: pick at random from the season's list, rotate and sway in code. Weather work in all: 24 gens (11 + 3 + 10).
