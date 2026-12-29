# Banner shroud (tower_banner_shroud): slow breath + swaying hem (0 generations, by hand)

He already stands (arms down, closed fists): no pose redrawn.
`shroud_f00..f70.png` (180x320; replace shroud_base + head; the old snow strip is NOT used: falling snow is weather of the plate and would break "background still", the snow dots in the base stay as a still) + `timing.json` (14 s loop, 100 ms step) + `banner_shroud_breath_360x640.gif`.
Moves: shoulders and robe 1 px every 7 s (hood follows 0.14 of a breath later), the ragged hem over the stairs sways 1 px (5 s period).
Background proof (every step vs the rest picture): 0 pixels change outside the body outline (+1 px); at most 170 on the 1 px rim where his own outline moves; ledge rows 258+: 0; rest frame == the still.
The pale light between arms and torso and the stairs are plate. Script `art/pixellab-cards-boosters/giantS.py`, `giantSanim.py`. Stills/numbers checked, not playback.
