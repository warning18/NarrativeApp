# Lantern giant (tower_lantern_giant): slow breath, cage flame, lantern glow (0 generations, by hand)

He already stands (arms down, cage head): no pose redrawn.
`lantern_f00..f14.png` (180x320, replace lantern_base + glow + glow_bright + flame strip + head) + `timing.json` (12.6 s loop, 100 ms step) + `lantern_giant_breath_360x640.gif`.
Moves: breath of shoulders and robe 1 px every 6.3 s (head follows 0.14 of a breath later), the cage flame 6 frames at 0.7 s a step, the glow of the robe's lanterns follows the breath (5 levels).
Background proof (every step vs the rest picture): 0 pixels change outside the body outline (+1 px); at most 88 on the 1 px rim where his own outline moves; ledge rows 258+: 0.
Body outline traced by hand + the window flood-filled from the sky; script `art/pixellab-cards-boosters/giantL.py`, `giantLanim.py`. Stills/numbers checked, not playback.
