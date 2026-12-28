# Painted cards, common, four styles (28 Dec), drafts, nothing in assets/
The user: "like paint traces". Method: PixelLab drew the brush marks themselves, alone on a plain background, no init image (`genK.py`, 7 gens): a sheet of four dry-brush strokes (K_strokes), a wave stroke with foam (K_wave), a row of dabbed triangles (K_tonga), a lotus (K_india), a wash (K_wash2); two others (K_corner arcs, K_wash flowers) were not used. By hand (`cardQ.py`): cut out, recoloured for each style (palette ramps), scaled (strokes 0.62) and placed: the border = overlapping strokes round all four sides; the name sits on one stroke; the picture window is a loose wash with rough edges, no frame; the text panel is bare vellum; the item at 5x. No stroke is drawn by code. The vellum sheet behind is a rounded rectangle (code).
- ink: black strokes, one small red dab bottom right.
- Hokusai: Prussian blue strokes, a blue wave stroke cut into a crest in each bottom corner (small, a blur at 112 px), pale blue wash and name stroke.
- Tonga: brown and black strokes, PixelLab's dabbed triangles along the top and bottom borders, tan wash.
- Indian: indigo strokes, PixelLab's lotus recoloured madder and indigo at the four corners, pale wash.
Boxes: UX-2's second set (window x28..188 y28..232, band x28..188 y238..272, panel x28..188 y278..372), the card back untouched. Boards: `docs/art/boards/card-painted-common.png` (cutlass mock-up, four in a row at 2x) and `card-painted-common-112-at-2x.png`.
Flaws: the border strokes are scaled down with a smooth filter (palette snapped), so their bristle texture is a little noisy; the Hokusai crest corners are weak; the wash edges are all the same shape; the left edge of the ink card has a notch.
Cost: 7 of the 14 left in this step; 18 of 25 used overall.

## v2 (by hand, 0 gens; the Manager's four notes)
1. The name stroke is the PixelLab stroke at 1:1 (51 px tall, full width), so the two-line name box (y238..272) sits fully on it; its tint contrasts with the text.
2. The border strokes are cut at 1:1 pixels (no scaling): a 22 px slice from the middle of each stroke, a median-filtered solid core, the dry streaks left at the two ends; the colours are a step lighter than the dark wall (ink 394A50, blue 4F8FBA, brown AD7757 at the top of the ramps); two strokes overlap on each side and at the corners.
3. The leftover blob at the left of the washes is cut out (only the main wash is kept) and each style's wash is varied (flip, scale). The notch in the left edge is gone with the new strokes.
4. The ink's red touch is a small rounded dab cut from a stroke's solid middle, not a triangle.
7 generations kept for the pick.
