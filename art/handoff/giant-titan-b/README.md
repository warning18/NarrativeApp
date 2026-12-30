# Titan, option (b): STILL draft of the standing version, arms down (0 generations, by hand; no animation yet)
`titan_standing_draft_180x320.png` (+360x640): the reaching hand and forearm are gone; the hanging left arm (screen left) and the shoulder are mirrored onto the right (below the shoulders from y 100, the right shoulder from y 36), so both arms hang; the two thumbs of the old hand mirrored in the middle read as a stone girdle/loincloth.
Head, crown, roots, chest, moss, cracks are the originals. Limits: the right side of the background (mist) behind the old hand is the mirror of the left side (a repaint, not the old plate); the middle girdle is a first try; if chosen, the animation (slow breath, cracks glow, background still) follows as for the others. Script `art/pixellab-cards-boosters/standT.py`.

## v2 (fixes)
The middle is now a real belt: a carved stone band with square ends, notches every 11 px and a knotted-root buckle, over a stone loincloth with vertical folds and plain cracked thighs (no rounded ends). The hair roots on the right are no longer cut: the mirror starts at x=119 so the strands run down over the shoulder. Still a draft, no animation.

## v3 (chosen by the user): ragged hem, mist over the thighs, animated (0 generations, by hand)
- `titan_standing_still_180x320.png` (+360x640) = frame 0 of the loop: the cloth under the belt now ends in ragged tatters (teeth of 4-8 px, 2-8 px deep) and the mist rises over the thighs with a clean lit cloud edge; both arms by the body; belt kept.
- `anim/titan_b_f00..f13.png` + `timing.json` (14 s loop, 100 ms step) + `titan_b_standing_breath_360x640.gif`: shoulders, chest and arms 1 px every 7 s, head 0.14 of a breath later, the crown's roots (top 24 rows) 0.28 later, the gold cracks glow softly with the breath (the glow layers are mirrored like the picture). Replace titan_base + cracks + head layers.
- Proof, every step vs frame 0: 0 pixels change outside the body outline (+1 px); at most 255 on the 1 px rim of his own outline; frame 0 == the still. Scripts `art/pixellab-cards-boosters/standT.py`, `giantTbanim.py`. Stills/numbers checked, not playback.
