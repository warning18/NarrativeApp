# Pouch card tear, 6 frames (UX-2, v2.10.285)

Built by code from your `pouch-card-blank-4x.png` (scaled to 122x262, hard alpha) and a jagged tear path painted by PixelLab (a ragged vertical crack, 1 gen; the crack growing and the halves moving are code). One strip serves all clans; no emblem in the frames.

- `pouch_tear_1.png` .. `pouch_tear_6.png`: 300x520 logical each, transparent, hard alpha, the same canvas for every frame; also `pouch_tear_strip.png` (1800x520, the six side by side).
- The card sits at x 89..211, y 0..262 (top centre) in frames 1 to 3; no offsets are needed there. In frames 4 to 6 the halves are already moved, rotated and fallen in the PNGs; no per-frame offsets to apply.
  1. intact.
  2. a jagged crack appears from the top, about 60 percent down.
  3. torn open: a thin dark gap (ink 090A14), the halves 2 px apart, the cut ragged with white paper fibres (E7E1CD, C9C2A6) and a dark edge shadow (28283A).
  4. the halves pull apart (14 px), twist (3 degrees) and drop 6 px.
  5. 36 px apart, 7 degrees, 26 px down.
  6. 62 px apart, 13 degrees, 70 px down.
- Emblem: draw it on each half and clip it to that half's alpha (as you said). The left half is the pixels left of the cut, the right half the pixels right of it.
- Preview: `docs/art/boards/pouch-tear-frames.png`, `pouch-tear.gif` (160 ms a frame). Cost: 1 gen of the cap 6 (the tear path; the second planned gen, a painted crack animation, was not needed because the crack and the fibres are cleaner by code).
