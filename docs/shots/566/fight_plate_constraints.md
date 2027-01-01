# Fight plate constraints on the real page (UX-3, 1 January 2027)

Measured on the Tower fight page (simple page), phone bars on (41 dp top, 48 dp bottom, plus the app's 12 dp), native hero, two foes.
The plate is drawn **cover-fit, centred, hard pixels** (`fight_backdrop.dart`, `_paintPlate`) into the page's box under the status bar.
On a screen under 700 dp high the box grows 118 dp up, so the **sky is cut first**.
Picture: `plate_constraints_gen_t1.png` (gen_t1 at x3 with the zones) and `plate_real_<size>.png`.

## How a 180 x 320 plate lands

| screen (dp) | box (dp) | dp per plate px | plate cols shown | plate rows shown |
|---|---|---|---|---|
| 360 x 640 | 360 x 657 (top 118 cut) | 2.05 | 175 of 180 (2-3 cut each side) | 58-320 (the top 57 rows are cut) |
| 384 x 832 | 384 x 731 | 2.28 | 168 (6 cut each side) | 0-320 |
| 412 x 915 | 412 x 814 | 2.54 | 162 (9 each side) | 0-320 |
| 430 x 932 | 430 x 831 | 2.60 | 165 (7-8 each side) | 0-320 |

Keep anything that matters inside **cols 10-170**.

## Rows, on a 180 x 320 plate (the same on every size within ±4 rows)

- **0-57:** visible on tall phones only. Cut under 700 dp high, so nothing there should be needed: sky, vault, banners' tops.
- **8-18, right side (cols 128-180):** the two round icons (info, chat).
- **95-128, cols 18-162:** the foes' name plates (dark, 76 dp high): whatever is there is covered.
- **~161-164:** where the foes' feet stand. The page lifts them about 17 rows above the plate's far floor.
- **178:** the far floor in today's table (`_farFloor`, gen_t1 = 178/320, free floor cols 46-134). A new plate should keep its far standing floor at about 175-180, flat and free of props between cols 40 and 140.
- **204-219, cols 58-128:** the hero's plate (health).
- **~228-232, cols 20-45:** the hero's feet (he stands left, in the foreground). That floor must be walkable and flat.
- **236-320:** behind the die strip. It is still drawn, but dimmed under the buttons and the weather's fade. Nothing needed here: plain floor.

The weather overlays stop at the die strip and fade over its last 160 dp.

## Pixel scale (the figures are never scaled to the plate)

The figures keep whole device pixels. On a 3x phone (step 2):
- the hero is 1.67 dp per art px;
- the foes are 1.33 dp per art px;
- the Naga is 0.9 of the hero.

| plate | dp per plate px (384 x 832) | one hero px = | one foe px = |
|---|---|---|---|
| 180 x 320 | 2.28 | 0.73 plate px | 0.58 plate px |
| 360 x 640 | 1.14 | 1.46 plate px | 1.17 plate px |

On a 180 x 320 plate the plate's pixels are 1.4 to 1.7 times coarser than the figures'. That is part of the "chibi" feeling: small fine figures on a blocky room.
A **360 x 640** plate matches the foes about 1:1 and the hero about 1:1.5. It also brings the room's scale closer: a foe about 45 art px tall is about 52 plate rows high, about 1/6 of the plate. Today it is 26 rows, 1/12.
For the same standing places, a 360 x 640 plate doubles every row above: foes' feet about 322-328, hero's feet about 456-464, die strip from about 472, name plates 190-256.

## The giant's page

It doesn't use a floor plate. The giant's own painting fills the screen, and the hero stands on a ledge at the bottom left, around screen y 600 on 384 x 832.
A floor plate only matters there if a giant's painting leaves its sky or walls open.
