# Drawer elements (batch 1), hand-off to UX-2

- `brimming_hand.png`, `open_vein.png`, `two_hands.png`: 16x16 in the skill-icon diamond (containers of ranger_aimed_shot, fireball, power_strike; the glyph reduced from a 32x32 PixelLab painting to 9 px, cream + the container's accent). Honest read: at 9 px the hand-with-drop reads as a drop, the cut reads as a bandage, the clasp is a blob; the painted 32x32 sources are on the board and in `art/pixellab-drawer/raw/` if the chip can take 32 px.
- `spark_orb_10.png`: 10x10, Apollo, hard alpha (a dark orb with a lightning bolt).
- `ice_crust_24.png`: 24x24, Apollo, a border of ice crystals with a clear middle, to lay over a foe die tile.
Board: `docs/art/boards/drawer-elements.png` (finished above, painted source below). Cost 10 PixelLab gens (cap 11): orb 1, icons 5 (open vein and clasp re-drawn twice), ice crust 2 (the first was a loose crystal, the second a frame). Calls in `art/pixellab-drawer/jobs.json`, script `gen.py`.

## Starter icons from the effects' first frames (17 Dec, user's direction; 0 gens)
`brimming_hand_from_frame_16.png` (and `_32`: exact 2x), `open_vein_from_frame_*`, `two_hands_from_frame_*`: the first 48 px frame of `pixel_fx/vfx_mana.png` (Mana), `vfx_drain.png` (drain), and Fire (`vfx_flame.png`) | Ice (`vfx_frost.png`) split down the middle, reduced by code to a 14 px glyph in 16x16 (BOX, then each pixel snapped to the frame's own colours), no diamond, hard alpha. Board with the source beside each: `docs/art/boards/drawer-starter-icons-frames.png`. They replace the earlier diamond versions (`brimming_hand.png`, `open_vein.png`, `two_hands.png`, kept). If a bolder, simpler redraw is wanted, PixelLab img2img from the frame is about 3 to 6 gens (cap 6); not spent.
