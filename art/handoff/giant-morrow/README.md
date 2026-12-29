# Claimant Morrow (claimant_morrow): small moves only (0 generations, by hand)

He is a stone head at rest with a hand on the ledge: no pose redrawn, no body breath (a statue). Small moves: the glow of the eye breathes (6 s, 8 levels), the sand is now a thin uneven trickle (v2): single grains (1-2 px) at irregular gaps, 1-2 px of sideways drift, three sand tones, 10-14 px/s, landing in a small heap on the beard that fades; the eye's glow has a 1 px halo.
`morrow_f00..f23.png` (180x320) + `timing.json` (12 s loop, 100 ms step) + `claimant_morrow_small_moves_360x640.gif`.
Proof: over the whole loop only about 300 pixels ever change, all inside the eye (x49-62,y91-104) and the trickle column (x105-113,y93-163); everything else, sky and ledge included, is pixel for pixel the rest picture.
Script `art/pixellab-cards-boosters/giantM.py`. Stills/numbers checked, not playback.
