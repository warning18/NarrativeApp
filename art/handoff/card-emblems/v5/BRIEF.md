# Card emblems v5 (the user's notes on board v4)

96 x 64, 8-bit palette PNGs, the cards' five ink colours; board `docs/art/boards/card-emblems-v5.png`.
- `emblem_gear.png`: DONE: the v4 composition (classic anvil in profile, hammer floating above, tilted) now with ink shading: slate highlights along the face edge, horn and waist, red accents on the face edge, a hammer head with a highlight and a red-banded handle. One try kept of two.
- `emblem_upgrade.png`: NOT DONE: the v3 picture as it was (open book, the stacked ornate arrow). Two img2img tries (strength 200 and 110) from the v3 picture asked for one clean arrow: the model kept the feathered stack. A real PixelLab inpaint of the arrow costs 10 gens (any 96x64 picture).
- `emblem_spell.png`: NOT DONE: the v3 scroll as it was (the red shield seal still in the middle). Three img2img tries (strength 200, 160, 130) did not remove it. A real inpaint of the seal costs 10 gens.
- `emblem_skill.png` the open book and `stat_point.png` the raised fist: unchanged.
Cost 10 gens of the cap 10 plus a few jobs that returned nothing (gear 2, upgrade 3, spell 3 tries; fetches of the first tries of each pair failed). Script `art/pixellab-emblems/gen.py`.
