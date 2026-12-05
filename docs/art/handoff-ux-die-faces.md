# Die face plates, sample (for UX mock, no wiring)
Files: `art/pixellab-dice/handoff/{flame,frost,void,liora}_die_face48.png` (48×48, Apollo forced, opaque square). Board: `docs/art/boards/die-faces-sample.png` (plate, plate with a 16 px glyph, and the 40 px size).
- Use as the face background in place of the code pattern; the glyph and the lamp shade stay on top as now. Dice: flame_die Ember, frost_die Ice, void_die Void glass, liora_die Living wood.
- Calm middle, carved border. The plates are square with their own carved border, so the corner radius of the tile should be small or the plate clipped.
- Cost: 6 gens of the cap 8 (4 first pass, 2 retries: flame and void had bright orbs in the middle, redone with a plain middle). Seeds: 11 first pass, 23 retries. Script `art/pixellab-dice/gen.py`.
- The full set (~28 dice) waits for the user's OK on the sample.
