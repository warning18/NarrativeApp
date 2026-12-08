# Orc warrior (basic_orc, unchanged): hand-off to UX-2

Approved by the user. Replaces the orc WARRIOR only (the other 4 orc callings stay as they are).

- `doll/orc_warrior_<direction>.png`: 48x48, 8 directions (`south`, `south_east`, `east`, `north_east`, `north`, `north_west`, `west`, `south_west`) for `assets/visuals/heroes/doll/`.
- `anim/orc_warrior_{idle,walk}_east.png`: idle 4 frames (192x48), walk 6 frames (288x48) for `assets/visuals/heroes/anim/`; `_west` mirrors included.
- Hard alpha, palette-reduced to the hero palette (`art/pixellab-icons-v2/palette_forced.png`).
- Walk: the PixelLab walk dropped the cloak and drew the sword across the body, so the walk frames are the east view with the walk's feet rows and a 1 px bob (code), sword and cloak stay on the back.
- No code, layout or id change. Same canvas as the old files.
