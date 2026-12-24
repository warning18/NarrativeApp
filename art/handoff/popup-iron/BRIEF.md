# Dark iron pop-ups (Art -> UX-3), the user's choice B of 24 Dec. Nothing wired. 0 gens, all by code (`art/pixellab-popups/build.py`).
Apollo iron, ink 090A14, flat dark centre 10141F so text stays readable. The Take face is **#C1121A** (the app's inkRed; a documented exception to Apollo), edge #E2353B, shadow #82101A. Use whole-pixel scales (x2 or x3). Sheet: `sheet.png`.
| file | size | nine-slice (insets) | use |
|---|---|---|---|
| `frame_9slice_24.png` | 24x24 | 8 on every side | the pop-up frame; edges tile (panel sizes 16+8n read cleanest) |
| `sheet_9slice_24x16.png` | 24x16 | left, right and top 8, bottom 0 | bottom sheet: top corners and top edge, side edges, OPEN bottom (stretch the middle row down) |
| `notice_9slice_16x12.png` | 16x12 | 4 | thin one-line notice, text 9-10 px inside |
| `tooltip_9slice_16.png` + `tooltip_tail_9x5.png` | 16x16 / 9x5 | 5 | tooltip body; the tail points down, its top row sits on the body's bottom edge |
| `btn_take.png`, `btn_take_pressed.png` | 16x14 | 4 | red Take, with a rivet at each corner |
| `btn_second.png`, `btn_second_pressed.png` | 16x14 | 4 | white outline second choice |
| `btn_disabled.png` | 16x14 | 4 | grey, can't press (text 577277) |
| `close.png`, `close_pressed.png` | 11x11 | none | close mark, 5 px in from the top-right corner |
Text: pale EBEDE9 on the dark centre, button labels EBEDE9, disabled 577277.
