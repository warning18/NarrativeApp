# Claimant Morrow (claimant_morrow): small moves only (0 generations, by hand)

He is a stone head at rest with a hand on the ledge: no pose redrawn, no body breath (a statue). Small moves: the glow of the eye breathes (6 s, 8 levels), the sand trickles in the crack (4 frames, 0.9 s a step).
`morrow_f00..f23.png` (180x320) + `timing.json` (12 s loop, 100 ms step) + `claimant_morrow_small_moves_360x640.gif`.
Proof: over the whole loop only 216 pixels ever change, all inside the eye (x51-60,y93-101) and the crack (x107-163,y93-163); everything else, sky and ledge included, is pixel for pixel the rest picture.
Script `art/pixellab-cards-boosters/giantM.py`. Stills/numbers checked, not playback.
