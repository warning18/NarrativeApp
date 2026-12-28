# Card directions, drafts (28 Dec), nothing in assets/
Four directions, common only, drawn by PixelLab at 216x400 (the API takes it, 1 gen per card), text prompts in `art/pixellab-cards-boosters/genE.py`, forced Apollo palette, no text. Files: `direction_<A-D>_216x400_raw.png` (PixelLab only) and `_with_window.png` (a picture window drawn by code to show the intent; its ground is a placeholder tiled from `card_bg_gear`). Boards: `docs/art/boards/card-directions-raw.png` and `card-directions-mock.png` (2x).
- A: carved dark oak planks with iron straps and nails. PixelLab drew a plank board only; the window is code. Strongest material, calm flat plank below.
- B: illuminated manuscript, painted border of red, blue and ochre interlace on vellum. The first try (no_background false) kept its tan backdrop; it is the only one that reads like a card page with a built-in large window. Outside is not transparent.
- C: heraldic woven cloth with a rope hem and a rod. Weakest: lumpy cloth, ragged bottom, a dark smudge in the middle; not a card shape.
- D: grey limestone slab with a flat bevelled border and iron pins (my own idea). Clean and calm, very pale.
First tries (scenes: an arch, a banner in a hall) are in rawC `E_*_0_s1`.
Cost: 7 gens (4 first tries, 3 retries with A, C, D). 

## v2 — corrected by hand (`*_v2.png`, board `docs/art/boards/card-directions-v2.png`)
No pasted window: the item sits in a place that belongs to the card. A: a recessed niche in the planks (darkened planks, shadow on the top and left walls, light lip) and a plain nailed board of PixelLab's own plank for name and number. B: the vellum itself inside the painted border, side ornament copied from the swirls, outer band cut. C: two PixelLab redraws as a real tapestry (`direction_C1`: gold-stitched wool with folds; `direction_C`: deep red wool in a rope border with a cream stitched braid; the transparent hole PixelLab left on the right is filled with wool colour). D: a carved hollow in the stone (darker stone, shadowed top and left). Code: `cardG.py`. Cost: 2 more gens (C), 9 of the 24 used, 15 left.
v2 B touch-up: the lower swirls are copied with their tails and feathered into the page, so the hard line at mid-height is gone. A and D v2 are not for the board: use the plain first versions (`direction_A_216x400_raw.png`, `direction_D_216x400_raw.png`).
