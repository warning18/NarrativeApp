# Large whole-card drafts (PixelLab, 208x344), draft only, nothing in assets/
Drawn at the large size first (2x the 104x172 card), 1 gen each, text only, forced Apollo palette, no text on the cards. `*_104x172.png` is the small card made from the large by box reduction and snapped to the Apollo palette (no hand clean-up yet). Backdrop corners are not transparent yet.
- parchment A: scroll frame with wood sides, window / name band / panel in three parts, light panel (`D_parchment_common_1_s2`).
- leather A: brown-orange leather with iron studs, window / belt band / panel, wavy edges (`D_leather_common_1_s2`).
- parchment B: dark carved wood frame with a rolled scroll, one big light page (no window/band split) (`D_parchment_common_2_s3`).
First tries (`D_parchment_common_0_s1`, `D_leather_common_0_s1`) are in art/pixellab-cards-boosters/rawC.
Board: docs/art/boards/card-large-drafts.png (large and small at 3x, one row per idea).
Scale: large = 2x art px, small = 1x. On a 384 dp page the large card at ~270 dp is 1.3 dp per art px, the small at ~104 art px wide is about 2.6 dp per art px.
Cost: 5 gens here (2 first tries + 3), 18 of 28 used for the cards, 10 left.

## Parchment card, exact slots (card_parchment_common_208x344.png)
PixelLab's wood frame and parchment (D_parchment_common_2_s3), the layout drawn by code: window 84x72 art px (168x144 at 2x), x20..188, y26..172 with a 2 px ink border, name band y176..204, text panel y208..320. Window, band and panel fill are code, not PixelLab; only the frame is. Two skeleton-guided tries (strength 150 and 250) changed almost nothing, so I dropped that route (2 gens). Total 20 of 28 used, 8 left.
Test at 315 px wide (112 dp phone): `card_parchment_common_315_smooth.png` (Lanczos) and `_315_nearest.png`; board `docs/art/boards/card-315-test.png` (original, nearest, smooth). 208 to 315 is an upscale of 1.51x, so nearest makes uneven pixels and smooth blurs the outline a little.

### v2 — parchment B finished by hand (0 gens)
`card_parchment_common_208x344.png`: straight rounded outer edge, 2 px ink outline, transparent outside, the fake letters on the side strips gone (covered by the window), the page between the slots plain. Slots at 208x344: window x20..188 y26..172 (168x144 image area x22..186 y28..170), name band y176..204, text panel y208..320 (fill x24..184 y212..316). Also 315 px versions (smooth, nearest).

### v3 — page kept whole, by hand (0 gens): `card_parchment_page_208x344.png`
PixelLab's page and rolled ends are kept; no boxes, no panel. The fake letters on the side strips are gone (the page colour is carried across row by row), the picture window is a 140x120 miniature set in the page (x34..174, y58..178) on today's `card_bg_gear` doubled, with an uneven 2 px ink edge and a thin tan lip, the ink line between name and text (y209..211) is a strip of pixels copied from the scroll's own shading, the outer edge is straight with a 2 px ink outline and transparent outside (no pale fringe). Name goes at y~182..206, text at y~216..300, straight on the page. 315 px versions `_315_smooth` and `_315_nearest`; board `docs/art/boards/card-size-compare.png` (157x260 at exactly 2x, 208 smooth, 208 nearest, all at 315 px wide).
Size options (no gen spent): the API's largest size is not verified here (the 180x400 border was made, so 400 px high works; a 240x400 call is the same ratio and would cost 1 gen if accepted, nothing if refused). 

### v4 — 216x400 layout placeholder (0 gens): `card_parchment_page_216x400_layout.png`
Made by hand from the 208x344 PixelLab card (56 rows and 8 columns of plain page/wood copied in), only to lay out UX-2's boxes before the real 216x400 card is generated (after the user chooses). Boxes on 216x400: pips y14..28 centred on the top roll, window x36..180 y56..216 (uneven ink edge), name zone y222..270, rule line y274..276, text zone y282..358, rolled end below y360. Board with the boxes drawn: `docs/art/boards/card-216x400-layout.png`. Flaws of the placeholder: the window ground is a mirrored crop of `card_bg_gear` (a dark patch in the middle), and the bottom corners of the page show a small step; the generated final replaces both.
