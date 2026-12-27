# Snow and rain over the words (#1842 b): audit, EN 384x832

Method: each page opened under snow and under rain (Tower sky forced); the render tree walked in paint order (support/weather_layers.dart PaintWalk); a full-screen weather painter that paints AFTER a page's text is over it.

| page | snow | rain |
|---|---|---|
| door (Enter) | over: the Tower's snow paints after the 4 texts of the page | same (the door has its own snow) |
| hero page | flakes layer behind (0 texts before it) but a second full-screen snow painter still paints after 18 texts | same |
| landing (fire) | over, after 19 texts | over: the sky's drift painter after 6 texts |
| pouches | over, after 11 texts | over, after 5 |
| cards | over, after 19 texts | not checked (same layer as pouches) |
| fork (doors) | over, after 23 texts | over, after 5 |
| fight | behind (draws its own, SnowFlakesLayer) | not checked |

Two layers do it: the weather scope's snow (WeatherScope, tower_look.dart) and the sky overlay (TowerSkyOverlay: rain, drift, dust, ash), both stacked above every page by tower_look.dart. Only the fight and the hero page's flakes hand the snow under their content (InkSnowBehind).

## Prototype B (claude/ux-2-1842-holes): left today, right with the pieces cut out of the weather
- proto-cards-snow-now-vs-holes.png: the cards page under snow. No flake falls on a card any more; flakes still fall in the gaps and on the bare art (the grey "Tap a card" line, lying on the art, is left as it is).
- proto-hero-snow-now-vs-holes.png: the hero page under snow: the two step buttons, the people's card and the red button are clear.
- Rain: the sky overlay is cut the same way (tower_look.dart); the cards flow under rain did not reach the cards in my harness, so there is no still for it yet.
- Frame cost (CPU side only: build, layout and paint recording, 120 frames each, in the test harness; the GPU raster is not measurable here): hero page snow 437 vs 422 µs, cards page snow 2414 vs 2158 µs, hero rain 1522 vs 1585 µs: no measurable extra (the differences go both ways, noise).

## Round 2 (claude/ux-2-1842-holes, registered inside the shared pieces)
No per-page edit: InkButton, InkPanel, InkChip, InkPaperPanel, InkTab, InkSlantPanel, InkTag, the tab banners, TowerTarotCard, TowerStyledCard, TowerHealthBand, TowerCoinChip and TowerBuyButton register themselves; the scope's snow, the sky overlay and the fog's wisp are cut round them (16 rects at most, the biggest; nothing happens without weather or without a piece). Left today, right with the holes: shared-snow-hero, shared-snow-cards, shared-rain-cards (rain is thin and light: little to see), shared-fog-descent (a Descent page under mist: few pieces there, the coin chip and the Fog tag). CPU frame cost on the cards page under snow: 293 vs 260 µs per frame (noise); GPU raster not measurable here.
