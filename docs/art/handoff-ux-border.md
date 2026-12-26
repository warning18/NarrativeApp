# Rocky border, final: ancient ruins, thin (v5) (for UX, no wiring from Art)

The approved picture: `docs/art/boards/border-v5-full.png` (the border around a 412×916 and a 360×640 Tower screen). Files: `art/pixellab-border/handoff_v5/` (PNG with alpha, Apollo palette, hard alpha). Draw at the Tower's art scale ×2 with nearest-neighbour.

| File | Size | Where it goes |
|---|---|---|
| `border5_corner_{tl,tr,bl,br}.png` | 40×40 | the four screen corners (a slab with a carved column drum) |
| `border5_edge_top.png`, `border5_edge_bottom.png` | 96×20 | tile left to right along the top and the bottom, starting 40 px (art) from each corner |
| `border5_edge_left.png`, `border5_edge_right.png` | 20×96 | tile top to bottom along the left and the right, starting 40 px from each corner |

- **Size on screen:** each edge is 20 art px = about 40 px thick at ×2; each corner is 40 art px = about 80 px. On a 412 wide phone that is about 10% of the width per side.
- **9-slice rule:** the screen in art px is the logical size / 2. Corners fixed. Each edge repeats its 96 px tile (the pattern has a 96 px period, so tiles join exactly); crop the last tile to fit. Where two runs of the same edge meet in the middle, the broken inner edge may step by a few px, which reads as stone.
- It sits in front of everything (the doll-theatre idea is dropped, so there is no depth effect), edges only; the centre is transparent. Keep controls clear of the 20 px edge band (the corners take 40).
- Look: two block courses with a Greek-key relief band, a stepped broken inner edge, moss and ivy, in the Tower backgrounds' colours.
- Cost: 4 gens of 10 (all rejected or unused) plus code; 6 unspent; the set is closed. Scripts `art/pixellab-border/build5.py`.
