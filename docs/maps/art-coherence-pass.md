# The maps' art: what a coherence pass would cover

Asked by the user (29 November): the maps are "better", but their art should
later be brought in line with the rest of the game. This is a first list for
planning with UX and Art, not a design. Nothing here is built or pictured yet;
picture first applies to every item.

The game's look is set in `docs/art/ART-DIRECTION.md`: chibi dark medieval
fantasy in Stitched Ink, one ink outline, flat colour, a muted warm palette,
hard edges, no glow, no gradient, no soft shadow.

## Where the maps differ today

| | Rest of the game | Maps today |
|---|---|---|
| Drawing | pixel art, 1 px ink outline, flat colour | vector shapes drawn by code: smooth curves, thin hairlines, anti-aliased edges (the globe's ground is hard pixels since v1.945; the rest is not) |
| Shading | none, or a few flat tones | soft washes: the chart's shaded relief, fog, the weather veil, halos under names, translucent clan tints |
| Palette | shared 63 colours, one ink; Apollo for skills, clans in their approved hues | each map look (Night, Parchment, Shroud) has its own colours in `map_charts.dart` and the city palette; not taken from the shared palette |
| Fonts | three: display (IM Fell SC), prose (Spectral), system (Pixelify Sans) | all three, mixed on one picture: land names in the pixel font, towns in prose, seats and districts in display, notes in the pixel font again |
| Marks | 16 px and 24 px pixel icons | drawn glyphs: houses, keeps, flags, locks, question marks, the party's ring, each map with its own set |
| Frames | iron frames, pixel chips | plain rounded cards and plates under names |

Between the maps themselves: the room plan, the city plan, the chart and the
globe were each drawn at a different time and do not share line weight, the
way water is drawn, the "you are here" mark or how unknown ground looks.

## What the pass would cover

1. **One ink and one line.** The same outline colour and weight on the room
   plan, the city plan and the chart, hard-edged. Decide once whether maps go
   fully pixel (drawn on a coarse grid and scaled) or stay vector with pixel
   marks; this is the main choice and wants two pictures side by side.
2. **Palette.** Rebuild Night, Parchment and Shroud from the shared palette
   (and say which of the three stay). Sea, land, roads, roofs and fog each get
   one named colour used by every map. Clan tints stay the clans' hues.
3. **Fonts.** A rule for which of the three fonts does what on a map, the same
   on every map, with the 12 px floor kept.
4. **Marks.** Towns, seats, keeps, locks, unknown places and the party's mark
   as pixel icons from one set (Art draws or harmonises, UX wires the icon
   files, Maps places them).
5. **Shading and weather.** Replace soft washes by flat tones or a pixel
   dither where they stay; decide whether the relief shading and the weather
   veil survive in the new look.
6. **Ground.** The land round a room's plan and a town's plan (asked before,
   still open), and one way of drawing water and unknown ground at all four
   levels.
7. **Frames and plates.** Name plates, the legend, the layer picker and the
   ladder in the game's frames and chips (UX's widgets).
8. **Painted plates.** Art's finding stands (`docs/art/design-maps-pixel.md`):
   a tileset laid on today's plans is exact and reusable; painted plates only
   for a few hero rooms. Town plates were dropped by the user once.

## Who does what

- **Maps:** layout, drawing code, the pictures for each choice, the tests.
- **UX:** the palette's named colours, fonts rule, shared widgets and frames.
- **Art:** the mark set, tiles and any painted plate, with the cost stated
  before each PixelLab call.
- **Core:** nothing expected; no rule, number or id changes.

## Suggested order

A. One town and one chart view drawn two ways (pixel grid, vector with pixel
marks), Night and Parchment, 360 wide: the user picks the direction.
B. Palette and fonts rule with UX, on the same two views.
C. Marks with Art.
D. Roll out level by level (room, town, chart, globe), one PR each.

## Not known yet

- What the user finds off first: the pictures in A should be shown before
  anything in this list is treated as agreed.
- The cost on slow phones of a pixel-grid chart; to be measured in A.
