# Blank Judge: final frames (lean forward and back + small gestures), 0 generations

`judge_f000.png` .. `judge_f079.png` (180x320, replace `judge_base` + `judge_chains_sway_4f` + `judge_head`; the plate and the ledge are in every frame and never move).
`timing.json`: 24 s loop, a step every 100 ms, `sequence[i]` = frame shown at i*100 ms.
Lean forward and back 8 s (shoulders sink 3 px, head 1 px later and further); head tilt around 9.5-13 s; censer swing 17-21.5 s;
the chains on the body swing at 0.8 s a frame. Whole pixels, no blur, no scaling. `judge_final_360x640.gif` is the loop at the page's size.
Script: `art/pixellab-cards-boosters/giantJfinal.py` (+ `giantJ.py`).
