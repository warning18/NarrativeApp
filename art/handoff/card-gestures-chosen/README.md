# The nine gestures the user chose (29 Dec), clean files for UX-2, nothing in assets/
Chosen: ink circle, ink sweep, ink drop; Hokusai arc, curl, moon, spray; Tonga planes, Tonga band. Dropped: ink split, ink cross, wave currents, Tonga triangles, steps, bars.
Per gesture, three files (216x400 art px, 0 gens):
- `card_<name>_bare_216x400.png`: the bare card (rounded vellum, thin dark edge, one hairline, the gesture), no item, no text, no halo.
- `gesture_<name>_layer_216x400.png`: the gesture alone on transparent, at its place on the card, clipped to y52..240 and the card shape.
- `gesture_<name>_sprite.png` and `gestures.json`: the cut-out sprite, its size and its position on the card, the hairline colour.
The gestures are PixelLab's, drawn alone on a plain background with no init image (genK.py); the Tonga ones are flattened by hand to one earth brown and one black; the wave ones are the blue pixels only. 1:1 pixels, no filter. The ink rarities (circle) are in `art/handoff/card-ink-rarities/`. Board: `docs/art/boards/card-gestures-chosen-9.png`.
Prompts, seeds and files are in `docs/art/catalogue.md` (section "Card gestures").
