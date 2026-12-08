# Ink tabs (Stats, Gear, Dice): the 17 pieces, hand-off to UX-2 (HELD until the user sees the board)

Style of the chosen alcove: pixel stone in the Tower palette (the 17 colours of `test/qa_tower_ink_palette_test.dart`), hard alpha, transparent outside, no text or numbers (you draw those in code).

| # | File | Size | Notes |
|---|---|---|---|
| 1 | ink_panel_edge.png | 192x16 | top edge of the panel: chipped stone, dark below; periodic (tiles horizontally); drawn by code |
| 2 | ink_tab_idle.png | 48x72 | hanging tag, dark cloth, thin paper-gold edge, two rivets; by code |
| 3 | ink_tab_active.png | 48x72 | the same in red |
| 4 | ink_seal.png | 64x64 | round carved-stone ring, empty centre (PixelLab) |
| 5 | ink_seal_red.png | 64x64 | the same in red (recoloured by code) |
| 6 | ink_radar_paper.png | 160x160 | round stone disc under the radar (PixelLab: it came out as carved cobbles in a ring, not parchment; dark enough for the grid on top) |
| 7 | ink_slot.png | 48x48 | round slot token, dark inside (the seal's ring with a dark fill) |
| 8 | ink_slot_active.png | 48x48 | red ring |
| 9-14 | ink_slot_{head,weapon,banner,body,legs,feet}.png | 24x24 | faint flat-grey silhouettes (PixelLab, then flattened to two greys) |
| 15 | ink_plinth.png | 64x20 | a low stone plinth under the standing hero (PixelLab) |
| 16 | ink_face_row.png | 192x20 | dark stone strip with a thin edge (PixelLab); not guaranteed to tile seamlessly, so crop or mirror it if a seam shows |
| 17 | ink_value_badge.png | 20x20 | small round token, empty centre; by code |

Sizes are exactly the ones you listed. Preview: `docs/art/boards/ink-tabs-pieces.png`, `ink-tabs-gear-mock.png`. Cost: 14 of the 22 gens (8 PixelLab pieces' first tries + the 6 silhouettes; the tag, the slot ring variants, the badge and the edge ended up by code).
