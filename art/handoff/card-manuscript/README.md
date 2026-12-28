# Manuscript card family (28 Dec), drafts, nothing in assets/
Direction B chosen by the user. Four rarities, each its own drawing, 216x400, shown reduced in the game. Board: `docs/art/boards/card-manuscript-family.png` (common, rare, epic, legendary, card back).
- common: the first PixelLab manuscript (direction B): ochre and red-brown border, simple corner swirls, sparse. Edge cleaned by hand (straight rounded edge, 1 px ink, transparent outside).
- rare: PixelLab, blue interlace on the border with ochre corner pieces. (`genF.py rare 1 120`: init = common, strength 120)
- epic: PixelLab, deep violet, fuller interlace with vines on the sides and corners.
- legendary: PixelLab, gold leaf, dense flourishes, gilded corners; a small gold crown at the top centre drawn by hand (PixelLab drew only a small ornament there).
- card back: `card_back_manuscript_52x88.png`, by hand: vellum field in a stitched ochre border, interlace corners, a small rose, 1 px dark edge. Not PixelLab.
Rarity is in the richness of the border (sparse corners, interlace, denser interlace and vines, gilded flourishes and a crown), not only the colour. Middle is calm and plain; the swirls sit at the top, with the lower corners lighter; UX-2's boxes may need the top swirls checked against the name zone.
Flaws: the crown is small; the three PixelLab frames share a brown frame with a gold chain, so common (a wider tan band) looks like a different family; the corner notches of the cleaned edge are slight; the common gen I tried (`F_common_0_s1`) came out as rich as rare, so I kept the first manuscript as common. Cost: 4 gens (3 tiers + 1 unused common try); 11 of the 15 left.

## v2 (by hand, 0 gens): `card_<tier>_216x400_v2.png`
The Manager's corrections: gold is for the legendary only. Common: plain brown wood frame (thinner), small corners, clean vellum (green specks removed). Rare: deep blue frame and blue interlace, larger corner pieces. Epic: deep violet frame and ornaments, the swirl and tail copied down both sides as vines. Legendary: wide gold-leaf frame (a gold band inside the ring) with gold flourishes instead of red, a crown 47 px wide standing on the top edge, the only card that breaks the outline. Code: `art/pixellab-cards-boosters/cardI.py` (recolour of the PixelLab drawings by luminance ramps; ornament mask by saturation, so the vellum shading is untouched). Boards: `docs/art/boards/card-manuscript-family-v2.png` (large), `card-manuscript-family-v2-and-112.png` (large and 112x207 on dark stone) and `card-manuscript-112-at-2x.png`.
Flaws: some orange accents remain inside the corners of rare and epic (the mask keeps the thin ones); the epic's side vines have a faint seam near the middle; the legendary's gold band is a plain stripe; the crown is small at 112 px wide (about 25 px). Spent: 0 gens; 11 of the 15 left.

## v3: `card_<tier>_216x400_v3.png` (4 gens: legendary and epic redrawn by PixelLab)
- legendary: PixelLab redraw (init = the rare, strength 50, `genG.py legendary 2 50`), with a crown seated in the top edge (points, a red gem), gold flourishes along both sides and corners, a gold pointed tip at the bottom, no inner stripe. The frame came out blue; I recoloured it (and its blue corners) to gold leaf by hand, the red gem kept. The crown is about 28 px wide, not 48.
- epic: PixelLab redraw (init = the old epic, strength 50, `genG.py epic 2 50`): one continuous violet vine running round the whole page, top to bottom on both sides. Edge straightened by hand.
- rare: warm accents (orange, gold) turned blue by hand. common: last green specks removed by hand.
Note: with strength 120 the redraws came back unchanged (2 gens lost); strength 50 works. Spent: 4 gens, 7 of the 11 left. Boards: `docs/art/boards/card-manuscript-family-v3.png` (large) and `card-manuscript-112-at-2x-v3.png` (the four at 112x207 on dark stone, shown at 2x).

## v4 (by hand, 0 gens)
- `card_epic_216x400_v4.png`, `card_legendary_216x400_v4.png`: the stray dark outline steps above and below the frame corners are gone. The frame is cut to its solid rectangle with a rounded 1 px ink edge (the legendary's crown and bottom tip stay outside it). The corners are slightly rounded, about 5 px, so they read as a small step at 1x. Common and rare stay v3.
- `card_back_manuscript_52x88_v2.png`: a card back close to the common's drawing, brown wood frame with grain, a vellum field, blue interlace corners and a blue eight-point rose, 1 px dark edge. The earlier red-and-ochre back stays as `card_back_manuscript_52x88.png`.
