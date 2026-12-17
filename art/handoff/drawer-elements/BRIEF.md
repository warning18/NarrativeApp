# Drawer elements (batch 1), hand-off to UX-2

- `brimming_hand.png`, `open_vein.png`, `two_hands.png`: 16x16 in the skill-icon diamond (containers of ranger_aimed_shot, fireball, power_strike; the glyph reduced from a 32x32 PixelLab painting to 9 px, cream + the container's accent). Honest read: at 9 px the hand-with-drop reads as a drop, the cut reads as a bandage, the clasp is a blob; the painted 32x32 sources are on the board and in `art/pixellab-drawer/raw/` if the chip can take 32 px.
- `spark_orb_10.png`: 10x10, Apollo, hard alpha (a dark orb with a lightning bolt).
- `ice_crust_24.png`: 24x24, Apollo, a border of ice crystals with a clear middle, to lay over a foe die tile.
Board: `docs/art/boards/drawer-elements.png` (finished above, painted source below). Cost 10 PixelLab gens (cap 11): orb 1, icons 5 (open vein and clasp re-drawn twice), ice crust 2 (the first was a loose crystal, the second a frame). Calls in `art/pixellab-drawer/jobs.json`, script `gen.py`.
