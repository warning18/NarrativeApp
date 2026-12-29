# Titan (descent_waking_finger), option (a): the present reaching pose, slow breath + moss glow (0 generations, by hand)
`titan_a_f00..f12.png` (180x320) + `timing.json` (14 s loop, 100 ms step) + `titan_a_present_pose_360x640.gif`.
Moves: shoulders, chest and arms 1 px every 7 s (head 0.14 later), the gold cracks' glow follows the breath. The reaching hand stays as drawn (its strike stays code).
Proof (every step vs the first): 0 pixels change outside the body outline (+1 px); at most 236 on the 1 px rim of the outline. Body mask: the pale mist/sky is plate (colour + size), ruins at the foot are plate. Script `art/pixellab-cards-boosters/giantT.py`, `giantTanim.py`. Stills/numbers checked, not playback.
