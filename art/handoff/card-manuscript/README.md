# Manuscript card family (28 Dec), drafts, nothing in assets/
Direction B chosen by the user. Four rarities, each its own drawing, 216x400, shown reduced in the game. Board: `docs/art/boards/card-manuscript-family.png` (common, rare, epic, legendary, card back).
- common: the first PixelLab manuscript (direction B): ochre and red-brown border, simple corner swirls, sparse. Edge cleaned by hand (straight rounded edge, 1 px ink, transparent outside).
- rare: PixelLab, blue interlace on the border with ochre corner pieces. (`genF.py rare 1 120`: init = common, strength 120)
- epic: PixelLab, deep violet, fuller interlace with vines on the sides and corners.
- legendary: PixelLab, gold leaf, dense flourishes, gilded corners; a small gold crown at the top centre drawn by hand (PixelLab drew only a small ornament there).
- card back: `card_back_manuscript_52x88.png`, by hand: vellum field in a stitched ochre border, interlace corners, a small rose, 1 px dark edge. Not PixelLab.
Rarity is in the richness of the border (sparse corners, interlace, denser interlace and vines, gilded flourishes and a crown), not only the colour. Middle is calm and plain; the swirls sit at the top, with the lower corners lighter; UX-2's boxes may need the top swirls checked against the name zone.
Flaws: the crown is small; the three PixelLab frames share a brown frame with a gold chain, so common (a wider tan band) looks like a different family; the corner notches of the cleaned edge are slight; the common gen I tried (`F_common_0_s1`) came out as rich as rare, so I kept the first manuscript as common. Cost: 4 gens (3 tiers + 1 unused common try); 11 of the 15 left.
