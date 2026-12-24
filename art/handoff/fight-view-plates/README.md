# Plates for the new fight view (hero from behind bottom left, 1-3 small foes at a far standing line) -- Art, 24 Dec, by code, 0 gens
Contact sheet: `contact-sheet.png` (also `docs/art/boards/fight-view-plates.png`): every plate we have, with the proposed far line (a horizontal line with two ticks at the left and right limits; green = suits, amber = partial, red = no). Data: `plates.json` (plate path, `suits`, `far_line_y` in px of the 320 plate, `far_line_pct`, `left_x`/`right_x` of the 180 plate, note). The values are by eye, +-8 px.
Counts: 45 plates looked at: 24 suit, 13 partial, 8 not.

## By zone
- Tower band 1 (floors 1-?): `tower_band1` partial (spiral stair, floor starts at 67%, rail in the way). Band 2: `tower_band2` yes (line y188, x42-138). Band 3: `tower_band3` yes (line y160, x52-128: the castle stair, UX-2's reference).
- Tower wardens: floor 5 `tower_ward5` yes (y190, x25-155); floor 15 `tower_ward15` partial (bell hall, the lit floor disc is at 66-90%); floor 25 `tower_ward25` partial (only the aisle x68-112 is free).
- Tower bosses: floor 10 `tower_boss10` yes (y205, x48-132); floor 20 `tower_boss20` partial (the table and the well take the middle); floor 30 `tower_boss30` NONE (the tower seen from outside; the giant plates replace it).
- Green Descent: `descent_hall` yes (y190, x55-125); `descent_nave` partial (y205, x50-130); `descent_cistern` partial (the pool blocks the middle, floor below 70%); `descent_rootstair`, `descent_hand`, `descent_gardener` NONE.
- The 30 world plates (`fight_plates/`): 17 suit (ash, burnt, caravanroad, cityroad x3, dunes, fields, ford, glass, hall, pass, quay, reeds, ruins, saltflats, shipdeck, snow, woods), 8 partial, 4 none (glass_greyhithe, terraces_akagiri, waves, waves_crossing: sea or stair, no floor).
- Not looked at as fight grounds: `tower_plates/` (80 plates c, h, r, s, v, x: floors and rooms of the Tower, seen on the contact sheet of the Tower; most have a floor at 70-100% and a wall or arch behind, they would suit as alternates for bands 1 and wards 15, 25 but I did not rate them one by one).
- Intro, level-up and city plates are not fight grounds.

## Zones with none, and the cost of new plates (no generation made)
A plate is 1 generation (`create_image_pixen` 180x320, as the Descent and the colossus plates), 2 to 3 tries each to land the far line and the free middle: 
| Zone | Need | Gens |
|---|---|---|
| Tower floor 30 (boss) | the tower top / parapet floor receding to a far wall | 2-3 |
| Tower band 1 | a plain stone hall floor, no stair in the way | 2-3 |
| Ward 15 and ward 25 | a wide floor in the bell hall / the nave without pews in the middle | 4-6 (2 each) |
| Descent: cistern, root stair, Hand, Gardener | a mossy floor receding, with the pool/roots/hand at the back | 4-8 (1-2 each) |
Total for every gap: 12 to 20 gens; the minimum (the Tower's floor 30 and band 1, the Descent's Hand and Gardener): 8 to 12. The giants' plates (my 5 colossus ones) already have a ledge at y 270-278 and a calm strip, but they put the hero at the left of the ledge: their far line is the giant itself.

## Second pass (Manager's ask): the 52 `tower_plates` rated, green Descent recolours, best plate per zone
`best_per_zone.png` / `best_per_zone.json` (plate, far_line_y, left_x/right_x). From the 52 Tower plates (c1-c6, h1-h14, r1-r14, s1-s8, v1-v6, x1-x4; the s and v series are stairs and vertical shafts: not usable): good floors receding with a far line at 55-62%: c1, c4, c5, c6, h1, r14, x1, x3, x2 (x4 and the s, v ones no). Best per zone: band 1 = `plate_c6` (corridor to a lit door; alt h1, c1); wards 15 = `plate_x3` (hall, lit floor receding to a dais), ward 25 = `plate_r14` (great hall with a stair at the far end); boss 20 = `plate_x1` (castle gate and stair), boss 30 = `plate_x2` (round courtyard before a lit tower); the rest keep the plates already in the game (band 2, band 3, ward 5, boss 10, Descent hall and nave). Descent cistern and deep: world plates recoloured by code in the Descent's ramp (`descent_green/descent_<ruins|hall|woods|quay|pass|ford>_green.png`, gradient map of the luminance on 090A14, 0F1F1F, 19332D, 25562E, 468232, 75A743, A8CA58): `descent_ruins_green` (arches receding, y150, x55-125) for the cistern, `descent_woods_green` (path receding, y165, x70-110) for the deep. Zones where nothing works: none left (every zone has a plate); the weakest are boss 30 (`plate_x2`: the far line is the tower's base, the floor is a courtyard ring) and the Descent's deep (a recolour, not a drawn plate).
Update: the Descent recolours were brought down to the darkness of `descent_hall` (the plate's pixels are ranked by luminance and given the hall's own share of each green: 53% of the second-darkest, 26% of the third, under 5% of the light ones), with one small warm lantern in `descent_ruins_green` (at 90,146) and `descent_woods_green` (at 88,138). By code, 0 gens.
Correction (UX-3, checked in the app at 360x800): the far line is where the feet go ON THE FLOOR, not the far wall's base. band 1 (plate_c6) 178 -> 203, band 3 172 (top step). The same rule applied to the others (+4 to +10 px): band 2 192, ward 5 198, ward 15 (x3) 208, ward 25 (r14) 200, Descent hall 200, Descent cistern (ruins) 162. The values of the plates not in the best-per-zone list (plates.json) are still the first by-eye ones: read them as 10 px too high.
