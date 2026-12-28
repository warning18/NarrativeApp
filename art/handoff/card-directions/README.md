# Card directions, drafts (28 Dec), nothing in assets/
Four directions, common only, drawn by PixelLab at 216x400 (the API takes it, 1 gen per card), text prompts in `art/pixellab-cards-boosters/genE.py`, forced Apollo palette, no text. Files: `direction_<A-D>_216x400_raw.png` (PixelLab only) and `_with_window.png` (a picture window drawn by code to show the intent; its ground is a placeholder tiled from `card_bg_gear`). Boards: `docs/art/boards/card-directions-raw.png` and `card-directions-mock.png` (2x).
- A: carved dark oak planks with iron straps and nails. PixelLab drew a plank board only; the window is code. Strongest material, calm flat plank below.
- B: illuminated manuscript, painted border of red, blue and ochre interlace on vellum. The first try (no_background false) kept its tan backdrop; it is the only one that reads like a card page with a built-in large window. Outside is not transparent.
- C: heraldic woven cloth with a rope hem and a rod. Weakest: lumpy cloth, ragged bottom, a dark smudge in the middle; not a card shape.
- D: grey limestone slab with a flat bevelled border and iron pins (my own idea). Clean and calm, very pale.
First tries (scenes: an arch, a banner in a hall) are in rawC `E_*_0_s1`.
Cost: 7 gens (4 first tries, 3 retries with A, C, D). 
