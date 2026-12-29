# Hero seen from behind: slow breath (0 generations, by hand)

For the 25 `assets/visuals/heroes/doll/<race>_<calling>_north.png` (48x48). Each `<name>_breath_<n>f.png` is a strip of n frames of 48x48;
`timing.json` gives the order and the milliseconds of each step (6.8 s loop). Rest frame (frame 0) is the original drawing, pixel for pixel.
Feet (rows from `feet_still_from`) never move. Shoulders sink 1 px, the skirt/cloak 0.08 of a breath later, the head 0.14 later
(1 px steps, seams on the calmest rows, no blur, no scaling). Same palette, same drawing.
`all_25_breathing.gif`: all 25 at 3x. I looked at stills of three heroes, not playback.
Script: `art/pixellab-cards-boosters/heroNorthBreath.py`.
