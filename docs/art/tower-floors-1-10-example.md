# Floors 1-10 example with bonfire transitions (free study, nothing bought)
The user: "propose transition for bonfires scenes... make for example only floor 1 to 10 with bonfire transitions".
## a) What is missing for floors 1-10
Have: Roots fight plate (pro zone 1, 180x320, `art/pixellab-tower30/raw/pro_z1.png`). Missing: (1) the Wells fight plate (zone 2, floors 6-10); (2) a BONFIRE scene for each zone (Roots, Wells): side view, the floor page's camera and stage contract, the same stone, lantern and thread of light as the fight plate; (3) one stair or landing between the zones (floors 5 to 6), seen as a floor-page plate. Warden floors 5 and 10 keep their ink plates, recoloured by code.
Cheaper idea: a bonfire is a PROP, not a plate: draw one bonfire (pixflux 64x64 transparent, 1 gen; a flame of 4 frames by pixminimax object animation 1-2 gens or by code) and set it on a floor-page plate of each zone (stand-ins: Roots c5, c6, r5, r13, h8; Wells s1, s3, v3, v4, h12). The scene then already "is the next room" because the plate is its zone's, and the fire's light (a warm gradient by code) lights the stone.
## b) What can change floor by floor without buying (code, 0 gens)
From one plate per zone, ten floors: (1) the ramp shifts by a fraction t per floor between the Roots ramp (near-black warm) and the Wells ramp (cooler, greener-blue): 10 gradient maps; (2) the thread of light: a pale column a little brighter and a few pixels wider each floor; (3) lanterns: how many flames are lit (flame pixels recoloured to wall colour for the unlit), a few more lit each floor; (4) water: a dark reflecting band on the far floor that rises a row or two per floor in the Wells (a gradient-mapped overlay); (5) haze: a blend toward the zone's haze colour that grows with height and covers the far end; (6) drips/rain: a few animated pixels by code in the Wells. All on the same 180x320 or 360x640 plate.
## c) Exact prices (receipts: create_image_pro 360x640 = 25 generations, 180x320 = 10)
| item | 180x320 | 360x640 |
|---|---|---|
| Wells fight plate | 10 | 25 |
| Roots bonfire scene (plate) | 10 | 25 |
| Wells bonfire scene (plate) | 10 | 25 |
| landing between zones | 10 | 25 |
| Roots fight plate redone at the new size | (have it) | 25 |
Full example, drawn as plates: 40 at 180x320; 100 at 360x640 (125 if the Roots fight plate is redone to match). Bonfire as a prop on stand-in plates instead of two bonfire plates: Wells fight plate 25 + bonfire prop 1 + flame animation 2 = 28 at 360x640 (13 at 180x320); with a retry on each picture add up to the same again (no retry without your word). The floor-by-floor variations are free.
