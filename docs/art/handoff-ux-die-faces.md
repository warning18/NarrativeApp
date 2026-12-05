# Die face plates, sample (for UX mock, no wiring)
Files: `art/pixellab-dice/handoff/{flame,frost,void,liora}_die_face48.png` (48×48, Apollo forced, opaque square). Board: `docs/art/boards/die-faces-sample.png` (plate, plate with a 16 px glyph, and the 40 px size).
- Use as the face background in place of the code pattern; the glyph and the lamp shade stay on top as now. Dice: flame_die Ember, frost_die Ice, void_die Void glass, liora_die Living wood.
- Calm middle, carved border. The plates are square with their own carved border, so the corner radius of the tile should be small or the plate clipped.
- Cost: 9 gens (cap 10 after the void redo): flame retry 2 (no dots), void: two failed tries with orbs, then a prompt with no "die" word gave a clean violet glass tile with veins. The first flame and void plates were dropped (pips). Final four files are in `handoff/`; the void one has a stone-grey border, a bit different from the others.
- The full set (~28 dice) waits for the user's OK on the sample.

## Ink version (5 Dec 2026, for UX's comparison sheet)
Files `art/pixellab-dice/handoff_ink/{flame,frost,void,liora}_die_face48_ink.png` (48×48). Tower ink look: dark ink ground with a wash tint per die (rust red, pale blue, violet, green), the same pale cream double-line frame on all four, thin hand-stroked cracks, frost lines, veins and leaf/grain strokes near the edges only, calm middle, no dots. 7 gens of the cap 8: PixelLab alone gave busy washes and orbs; the flat ink ground (init at strength 230) came back untouched, so the strokes are drawn by code (`art/pixellab-dice/ink_strokes.py`, 0 gens) on the PixelLab/flat plates. Board: `docs/art/boards/die-faces-sample.png` (top row today, bottom row ink; plate, plate with a 16 px glyph, 40 px).
