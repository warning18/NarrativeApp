# Rocky screen border, foreground frame for the doll-theatre look (picture first, nothing wired) (5 Dec 2026)

User: "a rocky screen border foreground like inside the tower for full screen". Dark jagged stone around the whole screen, transparent centre.

**Cost: 3 of the cap 10 gens.** PixelLab cannot make tileable jagged edges with a transparent centre, so it made 3 rough stone textures (`create_image_pixflux` 64×64, Apollo forced, seed 701, all first tries: `a` is regular bricks and is unused, `b` and `c` are rough cobbled rock) and the pieces are built **by code** (`art/pixellab-border/build.py`): the texture is darkened, a 32 px slice is mirrored to make a seamless strip, and a periodic jagged inner edge (64 px period) is cut, with a faint warm rim (7A4841 / 4D2B32) on the inner edge.

Scale: drawn at the Tower's ×2 pixel scale. A 412×915 phone is a 206×458 art canvas shown ×2.
Files `art/pixellab-border/final/`:
- `border_corner_{tl,tr,bl,br}.png` 40×40 (thicker, a diagonal bite).
- `border_edge_{top,bottom}_{a_main,b_var,c_var}.png` 64×28 (tile horizontally; the jagged depth is 9 to 18 px).
- `border_edge_{left,right}_{a_main,b_var,c_var}.png` 28×64 (tile vertically).
All three variants share the same silhouette, so they can be mixed at random along an edge; a_main and c_var use texture b (c_var offset), b_var uses texture c. Tiles start at 40 px from the corner; crop the last tile to fit.
Boards: `docs/art/boards/border-pieces.png` (contact sheet), `border-mock-screen.png` (a 206×458 screen shown ×2 with random variants). Honest notes: the edge texture reads as cobbled rock, not smooth cave wall; the rim light is faint on purpose; the corners are a diagonal bite rather than a rounded rock mass.

## v2 (5 Dec 2026): a frame that matches the Tower backgrounds
The user: "the border can be improved to match background quality". v1 (cobbled rock pieces) is kept but superseded.
- **1 gen spent** (4 of 10 in all): `create_image_pixflux` img2img at 180×400 from a code-drawn init (rock masses on a pink key centre, `gen2.py`, seed 801, strength 140). It came back as thin blue-black crystals, nowhere near the backgrounds, so it is **not used**.
- **v2 is built by code from the real Tower stone** (`build2.py`): crops of `fight_band2_scene` and `tower_band1` walls (same pixel density and palette), darkened to near black, cut into large irregular rock masses (a smooth jagged inner edge, 13 to 23 px thick on the sides, about 46 px radius corners), with the backgrounds' lit edge (grey 819796 then 394A50 shading in) and a faint warm rim (AD7757) on the inner edge. Transparent centre.
- Files: `art/pixellab-border/final/border_frame_v2.png` (180×400, the Tower's pixel density; draw it stretched to cover the screen, about ×2.29 on a 412×915 phone) and `border_frame_v2_x2.png` (360×800). One image, not tileable pieces: with the masses this big the 9-slice would show seams; the frame covers one screen size and can be scaled a little in height.
- Board `docs/art/boards/border-v2-compare.png`: v1 and v2 over the real `tower_band1` and `fight_band2_scene` at 412×915 (shown at half size).
- Honest notes: the rock fill is almost black, so the mass reads as a dark silhouette with a lit edge rather than as visible bricks; PixelLab's own try did not match, so v2 has no new PixelLab art in it (only the Tower's).

## v3 (5 Dec 2026): 9-slice pieces for any screen size (the Manager: phones go from 360×640 to 412×915, one stretched frame would smear)
Same look as v2 (the real Tower stone darkened, lit grey inner edge, faint warm rim, jagged irregular masses), cut into pieces by code (`build3.py`), **0 new gens** (4 of 10 used in all):
- `art/pixellab-border/final/border3_corner_{tl,tr,bl,br}.png` 52×52.
- `border3_edge_{top,bottom}.png` 96×32 and `border3_edge_{left,right}.png` 32×96: tileable along their length (the jagged depth is periodic with a 96 px period, so tile after tile joins exactly), 19±10 px thick on the top and 17±10 on the sides at art scale.
- Use: draw at the Tower's art scale ×2. Corners at the four corners; run the edge tiles from 52 px after each corner, crop the last tile. Where two runs meet (the middle of each side) the jagged edge may step by a few px; that reads as rock.
- Boards: `docs/art/boards/border-v3-pieces.png` (the pieces) and `border-v3-mock.png` (composed by the same rule over the real `tower_band1` and `fight_band2_scene`, at 412×915 and at 360×640, half size). The single images `border_frame_v2*.png` are superseded.

## v4 and v5 (6 Dec 2026): ancient ruins, in the Tower's own stone
The user: "Redo it but with ancient ruins like inspired from background." Not plain rock any more. **0 new gens** (4 of 10 used in all; 6 unspent), all by code (`build4.py`, thin variant `build5.py`) in the backgrounds' palette and grain (stone faces 202E37 to 2D4048, light bevel 577277, seams 10141F, lit edge 819796 with a faint warm rim AD7757, moss in the backgrounds' greens).
- **Edges** (tileable, period 96): two courses of cut blocks with seams, a carved recessed **Greek-key relief band** between them, a stepped broken inner edge with chipped block corners, cracks, moss tufts and ivy strands hanging past the broken edge.
- **Corners:** a square slab with a **column drum** seen from the front (concentric carved rings, lit top left) and a chipped inner corner, a little moss.
- **Picked by the user (6 Dec): v5, the thin ruins, with the code corners; set closed, 4 of 10 gens used, 6 unspent.** Handed to UX in `docs/art/handoff-ux-border.md` (files `art/pixellab-border/handoff_v5/`, Apollo snap, board `border-v5-full.png`).
- **v4**: edges 96×28, corners 52×52 (`border4_*`). **v5, the thin one**: edges 96×20, corners 40×40 (`border5_*`), about 40 px of the 412 px phone screen per side at ×2 (v4: 56). Same drawing, tighter.
- Same 9-slice use as v3: corners at the four corners, edge tiles from the corner width on, crop the last tile; bottom and right are flips.
- Boards: `docs/art/boards/border-v4-compare.png` (v3 rock vs v4 ruins over `tower_band1` and `fight_band2_scene`), `border-v4-full.png` (v4 around a full 412×916 Tower screen and a 360×640 one), `border-v4-pieces.png`, and the same three for v5 (`border-v5-*`; its compare board is v3 vs the thin ruins).
- Honest notes: the corner drum reads as a carved round capital, not a broken column shaft; a PixelLab capital or relief band could be better, but the code ones are clean and match the grain, so I spent no gens. The meeting point of two edge runs may step by a few px.

## Status: NOT USED (the user, 6 Dec 2026, after an in-game try)
After seeing the thin ruins border (v5) wired in the game, the user said "Remove". The border does not ship. The files stay under `art/pixellab-border/` as they are (v1 to v5, handoff_v5, scripts).
