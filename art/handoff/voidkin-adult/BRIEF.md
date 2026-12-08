# Voidkin adult set: hand-off to UX-2

Approved by the user (all five callings). Replaces the current voidkin files, same names and sizes.

- `doll/voidkin_<calling>_<direction>.png`: 48x48, 8 directions (`south`, `south_east`, `east`, `north_east`, `north`, `north_west`, `west`, `south_west`), to replace `assets/visuals/heroes/doll/`.
- `anim/voidkin_<calling>_{idle,walk}_east.png`: idle 4 frames (192x48), walk 6 frames (288x48), to replace `assets/visuals/heroes/anim/`. `_west` strips are the east ones mirrored, in case the code does not mirror.
- Callings: warrior, mage, rogue, cleric, ranger. Hard alpha, palette-reduced to the hero palette (`art/pixellab-icons-v2/palette_forced.png`).
- Look: black skin, small white eyes, no horns, less chibi; simple base clothes. Warrior keeps long hair.
- No layout, code or id change. Check the pivot/feet row is unchanged (same 48x48 canvas).
- Source and prompts: `docs/art/hero-adult-test.md`, `docs/art/catalogue.md`.
