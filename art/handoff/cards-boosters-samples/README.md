# Cards and boosters: two directions, samples (Art -> UX-2, user request 28 Dec). NOT in assets/; the user chooses first.
Boards: `docs/art/boards/cards-boosters-packets.png` and `cards-boosters-frames.png`.
**Packets** (`packets/A|B/packet_<A|B>_<gear|supplies|crows>_<closed|cracked|open>.png`, 46 wide: closed 46x88 / crows 46x102, open 46x146 / crows 46x160, transparent, hard alpha; the open one shows the real card backs rising from the mouth):
- A = today's sealed letter, richer: a paper tint per kind (cold slate, warm tan, pale grey), the ribbon and the seal in the kind's colour, a bigger seal (radius 16 for 14), a stitched inner border, reinforced corners. Code, on the earlier generated base (`art/pixellab-packets/`).
- B = a medieval pack: leather or cloth, a gathered CRIMPED top bound with twine and a knot, a stitched edge, one BIG stamped emblem on a pressed disc; cracked = the crimp split and the stamp cracked; open = torn mouth, flaps folded, cards rising. The closed gear pack is generated (PixelLab image-to-image from a code skeleton, `art/pixellab-cards-boosters/raw/gearB_0_s1.png`); supplies and crows are the same pack with a palette map and the kind's own emblem stamped (code); cracked and open by code.
**Frames** (`frames/frame_<A|B>_<common|rare|legendary>.png`, 104x172, transparent centre, 11 px border, thicker bottom edge): by code, Apollo. Rarity reads from the SHAPE, not only the colour:
- A: one family: a bevelled metal band; common plain with ticks, rare corner brackets + a gem at top and bottom, legendary gold with crowns at the corners, a crest top and bottom and finials on the sides.
- B: iron plate + leather (gold inlay for legendary) with riveted studs that count up (common cut corners and none, rare 8, legendary 20) and, for legendary, a crown edge of five teeth with one broken.
**Gens used: 3 of 24** (A 0; B 3: the pack, seed 1 st 110 kept, seed 2 st 170 and seed 3 text-only not used).
**Firm cost of the full set** (11 packet kinds (gear, supplies, purse, gamble, six clans, blank) x 3 states = 33 images; 5 frames x normal and dim = 10 per direction):
- A: packets 0 gens (code on the existing base); frames 0 gens (code). Optional hand-painted polish of the legendary frame: 3.
- B: packets: the generated pack is done (3 gens spent); the other kinds and states by code from it (palette maps, emblem stamps, tear and open): 0 more; optional hand-painted open pack per kind family: up to 4. Frames 0 gens (code); optional polish of the legendary crown: 3.
- So the full set: A about 0 to 3 more gens, B about 0 to 7 more.
