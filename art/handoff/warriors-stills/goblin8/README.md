# Olive goblin, 8 views, 38 px tall, 48x48 canvas, feet on row 46
By hand, 0 generations. Source: the user's own 8 views (docs/feedback/goblin-ref). Each view: Apollo vest (leather browns, one patch, stitches) and goggles pushed up (strap, brass rims, blue lenses) painted on the 64x64 view (src/dressed64_*.png, scripts in src/), then reduced to 38 tall by the same block-majority as the south still (same window for all 8, so size and feet line match).
Files: goblin_olive_38_<direction>.png (south, south-east, east, north-east, north, north-west, west, south-west). goblin_8views_38_x7.png = all eight at x7.
The south of this set is now also ../goblin_olive_38_48.png (the first approved south is kept as goblin_olive_38_48_v1_approved.png), so the turntable never jumps. East and west are not mirrors of each other in the reference, so they are painted separately.

Revision 2: north has the strap only (no lenses); the back 3/4 views keep a thin rim; east and west close the vest's outline at the shoulder and show the bare arm.

Revision 3: east and west corrected: the vest is on the torso (patch, hem), the near arm is bare green from the shoulder to the hand with the original outline, only a thin strap crosses the top of the shoulder. compare_east_west_original_vs_dressed.png = original east | dressed east | original west | dressed west. All figures stay inside the 48 frame (east x 13-32, west x 15-34).

Revision 4: the 38 px reduction had dropped the outer outline on the near arm (east left, west right) and on the west face's front edge; a 1 px ink line was added outside the figure on those two views (13 pixels each). These two final files are the references (the src/ scripts do not add it).

## Deliverable set (new rule: never shrink)
native64/goblin_olive_64_<direction>.png: the 8 dressed views at the native 64x64 (figure 47 tall), same feet row (bottom of the figure at row 53) in all 8; north without lenses, NE/NW with a thin rim, east and west with the vest on the torso, the bare near arm and a closed outline. goblin_8views_64_x5.png is the sheet. The 38 px files above are kept aside, unused. In game the goblin should be shown at 38 beside the human's 43.
