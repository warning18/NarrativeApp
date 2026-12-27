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
