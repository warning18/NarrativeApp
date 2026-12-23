# Descent Gardener: one look, still + clips (Art -> UX-2)
Art does not touch lib/ or ids. Cleaned look (moss two greens, cloak three browns, beard three tones), 0 gens for the colour pass.
- `descent_gardener_south.png` 48x48 front still (feet row 44). 
- `anim/descent_gardener_idle_8f.png` 384x48, 8 frames, frame 0 = still, 6 fps ping-pong. Breath is baked in (code): FoeBreath OFF for him. Head, beard, lantern, feet do not move.
- `anim/descent_gardener_attack_8f.png` 384x48, 8 frames, frame 0 = still, 10 fps once, then back to idle. He lifts the staff and slams it into the ground (leans forward). No effect drawn. Feet row 44-46 (staff tip reaches 46 in frame 6). Colours snapped to the still's palette.
- `side/gardener_east.png`, `gardener_west.png`, `gardener_idle_east.png`, `gardener_idle_west.png`: same calm pass on the views used elsewhere (same sizes as before; replace assets/visuals/descent/gardener_idle_east.png). 
Gens: 4 attack tries (the 4th used), 0 for the rest. Staff redrawn by code in attack frames 5-8 (brown of frames 1-4) and loose specks removed in the last frame (art/pixellab-descent/gardener-pass/staff_fix.py). GIFs/boards: docs/art/boards/gardener-*.gif.
