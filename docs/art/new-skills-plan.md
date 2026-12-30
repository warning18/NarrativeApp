# New skills: rain of arrows, pillar of fire, saint sword, ink of death, berserker's hammer (PixelLab, the user's request via the Manager)

Pieces (UX-2 animates them in code; transparent, Apollo forced palette, 1 px dark ink, original pixel style). One piece = one `create_image_pixflux` call = **1 generation** (tool help; the receipt line is read after the first call; stop if it differs).
| skill | piece | size |
|---|---|---|
| rain of arrows | arrow (pointing down, speed streak) | 24x64 |
| pillar of fire | fire pillar | 48x96 |
| | fire foot (ring of fire on the ground) | 64x32 |
| saint sword | sword of light (pointing down) | 32x96 |
| | shafts of light | 64x96 |
| ink of death | big Japanese brush | 48x64 |
| | ink stroke | 96x48 |
| berserker's hammer | hammer (other sizes made by hand from this one, free) | 48x48 |
| | sparks | 32x32 |
Prompts: `art/pixellab-newskills/gen.py` (dict P + common tail). **Quote: 9 pieces x 1 try = 9; cap 30 in all, retries included (the Manager's cap); expected 12-18.** Stop at 30 or when the Manager says. Files: `art/handoff/new-skills/<skill>/<piece>.png` (+ GIFs of the pieces moving, made by hand from the pieces for the user to see), palette-checked.
