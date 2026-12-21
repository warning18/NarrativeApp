# Card emblems v4 (the user's notes on board v3; the set that goes to UX-2 if the user OKs)

96 x 64, 8-bit palette PNGs (emblems with the border-connected cream/khaki ground keyed out; `stat_point.png` a full picture), the cards' five ink colours, PixelLab. Board `docs/art/boards/card-emblems-v4.png`.
- `emblem_skill.png`: the open book, unchanged from v3.
- `emblem_upgrade.png`: **a closed black book with one clean red arrow** (shaft and one head) rising diagonally across it. Honest: the arrow is exactly as asked but the book is closed and drawn in a three-quarter view, not the open book of the skill card; keeping the open book gave an ornate feathered arrow (v3) or no arrow, so I took the clean-arrow version.
- `emblem_gear.png`: a classic anvil in profile (horn left, flat face, waist, wide foot) with a sledge hammer floating above it, tilted down to the right, head black; the handle is RED, not brown/khaki (the five-colour palette has no brown), no glow. Made with the reference as the init image.
- `emblem_spell.png`: the scroll with the writing lines and a red ribbon, **no seal in the middle**; it is now a large framed parchment filling the picture, with a small red knot at the top and a bow at the bottom edge; the writing is faint khaki lines.
- `stat_point.png`: the raised fist on the red circle, as in v2 A, on a plain cream ground, unchanged.
Cost 8 gens of the cap 8 (gear 1 + 1 duplicate try, upgrade 4 tries, spell 3 tries; the arrow and the seal resisted img2img, so the last two were fresh prompts). Script `art/pixellab-emblems/gen.py`.
