# Tattoo tiles for the clan pouch card backs (picture first, nothing wired) (5 Dec 2026)

User: "sigils like tattoos from Samoa, Tonga or Thailand", "the same cream as the centre", "less neon, more shadowish". Dark ink (151D28) and a grey (394A50) on the card's cream (E7D5B3). No rarity colours (UX's halo shows rarity).

**Cost: 8 of the cap 12 gens.** First pass 6 (`create_image_pixen`, 16 px for band, corner, cap, spine; 28 px for the two yantras, seed 501), plus 2 retries of the yantras (seed 511).
- PixelLab gave **noise at 16 px** (a black and white checker), so the four 16 px tiles are **drawn by code** (`art/pixellab-tattoo/tiles.py`): crisp single-pixel lines.
- The two sak-yant motifs are PixelLab: `yantra1` (retry, 28 px cropped to 22: a square frame with a lotus inside, rows of gaps for dots) and `yantra2` (first try, a small mandala/star, sparse). Snapped to the ink and grey, the cream made transparent.

| Tile | File (`art/pixellab-tattoo/final/`) | Size | What |
|---|---|---|---|
| band | `tattoo_band.png` | 16×16, repeats horizontally | teeth hanging from a top line, spearheads rising from a bottom line, a wave between |
| corner | `tattoo_corner.png` | 16×16 | the top-left corner; flip for the other three |
| cap | `tattoo_cap.png` | 16×16 | a spearhead end cap pointing right; rotate for the other ends |
| spine | `tattoo_spine.png` | 16×16, repeats vertically | stacked diamonds and chevrons on the centre line |
| yantra1, yantra2 | `tattoo_yantra{1,2}.png` | 22×22 and 28×28, transparent | sak-yant motifs for the centre |

Boards: `docs/art/boards/tattoo-tiles.png` (contact sheet on the card cream), `tattoo-mock-card.png` (a 120×168 card back assembled from the tiles, shown ×4: bands on the four sides rotated, flipped corners, spine with two caps, a yantra in the middle). Honest notes: the corner is now a mitred join of the two bands (no notch; fixed by code, 0 gens); yantra2 is sparse and weaker than yantra1; Polynesian style here is a clean geometric reading (teeth, waves, spearheads), not a copy of any real tatau.
