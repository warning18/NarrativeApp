# Tower stairs concept (30 Nov 2026)
One staircase per band, no weather painted in. 5 gens (3 first tries + 2 retries: band1 and band3 redrawn from the inside / open-air).
Picked rows: band1=band1b, band2=band2, band3=band3b (raw/). Final concept files: final/fight_bandN_scene_stairs_concept.png (360x640, 180x320 x2).
Known small fixes before final: band3 has two painted clouds and tiny text on the banner (paint out in code). Dice plates and final set wait for the user's pick.
Board: docs/art/boards/tower-stairs-concept.png

## Improve pass (30 Nov)
img2img from the concepts (band3 init cleaned of clouds and banner text in code). Strength 300 changed too little (3 gens); strength 200 seed 64 gave the improved files (3 gens): final/fight_bandN_scene_stairs_improved.png (raw/imp2_*).
Mistake: gen.py had no main guard and improve.py's import re-ran it, making 5 unplanned concept gens (raw/stray_*, unused). Fixed.
Gens for the stairs work so far: 5 concept + 5 stray + 6 improve = 16. Board: docs/art/boards/tower-stairs-improved.png

## Detail pass (30 Nov) bands 2 and 3
4 gens: strength 130 (det1_*) then 70 (det2_*). Band 3 det2 is rich (braziers, crenels, keep); clouds and a small figure painted out in code (det2_band3_clean.png). Band 2 still has a black void around the arch; code fill or one more try needed. Running total for the stairs work: 20.

## Final scenes (30 Nov)
Band 2 retry (strength 60, seed 67, 1 gen): walls, carpet, sconce, statue, rubble (raw/det3_band2). Band 3 cloud edges cleaned in code.
Final files: final/fight_band{1,2,3}_scene_stairs_final.png (360x640; band1 = the improved one). Board: docs/art/boards/tower-stairs-final.png. Stairs total 21 gens. Dice plates wait for a new OK.
