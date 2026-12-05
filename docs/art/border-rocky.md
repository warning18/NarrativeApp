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
