# New peoples for the Tower (orc -> Troll, dwarf -> Goblin, elf -> Naga): inventory and quote (nothing bought)

## 1. Every picture where a warrior of a people appears today (read from origin/main)
Per people (orc, dwarf, elf, also human, voidkin), the WARRIOR:
| # | file | what | size / frames | used by |
|---|---|---|---|---|
| 1 | `heroes/doll/<people>_warrior_<dir>.png` | turntable, 8 directions (south, south_east, east, north_east, north, north_west, west, south_west) | 48x48 each, 8 files | character page (HeroDollStage), tower door hero, hero portrait, calling tiles, the fight page's hero from behind uses `_north` |
| 2 | `heroes/doll_breath/<people>_warrior_north_breath_6f.png` | the hero seen from behind, slow breath (Art's, round of 30 Dec) | 6 frames of 48x48 (288x48) | fight page (colossus and boss scenes) |
| 3 | `heroes/anim/<people>_warrior_idle_east.png` | idle | 9 frames of 48x48 (432x48) | hero arrival / scene stage |
| 4 | `heroes/anim/<people>_warrior_walk_east.png` | walk in | 6 frames of 48x48 (288x48) | tower bonfire arrival |
| 5 | `tower_bonfire/<people>_warrior_sit_east.png` | sitting at the fire | 9 frames of 64x64 (576x64) | tower bonfire |
| 6 | `heroes/<people>_idle_east / walk_east / walk_west / stand_east / stand_west.png` (orc and dwarf only; the others use the calling's figure) | legacy figure by people | 48x48, walk 6 frames | `heroSpriteFor` fallback, hero heads, scene stage |
| 7 | `hero_north/<people>.png`, `levelup/hero_<people>.png` (orc, dwarf only) | back view, level-up picture | 48x48 | fight fallback, level-up screen |
| 8 | `races/<people>.png` | the people's own icon | 48x48 | people choice page |
| 9 | `tower_skill_pics/<people>_*.png` (orc_bloodlust, dwarf_forgeheart, dwarf_hammer_blow) | the people's skill pictures | small | skill pages (follow the new skills, not the warrior) |
So a warrior = 8 turntable + 1 breath strip + 2 anim strips + 1 sit strip (+ icon, legacy and level-up 48x48 pictures) = 12-17 files; the same set exists for every people x 5 callings (25 doll sets, 50 anim strips, 25 sit strips).

## 2. Reuse / redraw
- Reuse as they are: the calling gear logic, the file names and sizes (48x48; sit 64x64), the pipeline (turntable -> breath by hand -> idle -> walk -> sit), my scripts for the breath strip (`heroNorthBreath.py`), the foot rule (`footInset 4`).
- Redraw for Troll, Goblin, Naga warriors: items 1, 3, 4, 5 (all new bodies), 8 (icon), 6/7 (legacy and level-up pictures, by hand from the new doll). Item 2 (breath from behind) is made by hand from the north view: free.
- Human and voidkin: nothing is needed technically. Style: the new three are asked 'less chibi, more realistic'; today's human/voidkin warriors are the chibi proportions, so on the people-choice page and the calling tiles the five will not match. Recommendation: judge it on the three stills first; a later restyle of human + voidkin warriors costs about as much as one still each (3-4 gens each) plus their strips by hand/pixminimax. Not in the figures below.
- Canvas: a tall Troll at 48 would fill the frame (figures are 44 tall); the game must allow a 64x64 frame for the Troll (foot inset, scale) or draw him 44 tall and wide. The Goblin is drawn small inside the 48 frame (about 34 tall). PixelLab prices are the same at 48 and 64.

## 3. Prices (from the tools' own help; one call's receipt is read after the first call)
- create_character v3 from text: 2 generations at 16-90 px (so 48 and 64), 3 at 91-128; BUT from text it always draws a two-armed, two-legged humanoid, so for the Naga (tail) a picture must lead.
- create_character v3 WITH a reference picture (a straight-on south sprite): ceil(w*h*8/65536) = 1 generation at 48 or 64 px, 8 directions.
- Still pictures: create_image_pixflux 64x64, 1 generation a try.
- Animations: pixminimax 1 generation per direction for any 4- or 8-frame clip; skeleton-v3 template 2-4 per direction (a walk 3).
- Pro rotation (to rotate a body v3 gets wrong): 10 up to 85 px.
### One warrior, per people
| step | standard | cheaper |
|---|---|---|
| STILL for the user (pixflux, south, 3 tries) | 3 | 3 |
| the character, 8 directions, from the chosen still (v3 + reference), 1 retry | 2 | 2 |
| idle east 9f (pixminimax 8f, 2 tries) | 2 | by hand (free) |
| walk east 6f (pixminimax custom 8f, 2 tries; or skeleton-v3 3) | 4 | 2 |
| sit by the fire 64x64 (pixminimax, 2 tries) | 2 | by hand (free, from the east view) |
| breath from behind, icon, legacy and level-up pictures | free | free |
| spare for a bad piece | 3 | 1 |
| **total per people** | **about 16** | **about 8** |
| **three peoples** | **about 48** | **about 24** |
(Naga extra risk: v3 + reference may give her legs; fallback is Pro rotation of the drawn tail sprite at 10 generations a try, say up to +20: stated, not included.)
### The other four callings later (mage, rogue, cleric, ranger), per people
- A new gear set on the same body: create_character_state / reference redraw: about 2-3 gens a calling, then the same animations: standard about 11 per calling-people (so 4 callings x 3 peoples = 12 sets, about 130), cheaper about 5 (about 60).
## 4. Looks to aim for
- Troll: tall, calm, large hands, abstract ritual tattoos (geometric bands, not copied from any real people's sacred motifs); heavy wrapped hammer or axe as today's warrior; grey-green or slate skin in Apollo greens/greys.
- Goblin: small and thin, big head and ears, goggles/tools, an overbuilt homemade hammer bigger than its owner, patched leather; warm Apollo browns and oranges.
- Naga: dignified, from the sea, long coiled tail instead of legs, scale armour on the torso, a spear or hammer held in both hands; blues/teals and pale gold. Legs or tail: a TAIL works with the poses we have (stand, turntable, idle, breath, sit coiled at the fire); the walk is a slither (pixminimax or a hand row-shift undulation); gear is one sprite per calling (no layered legs), so nothing depends on legs. The lowest pixel row of the tail takes the foot row. Legs would be safer with the tool but are not a Naga.
## 5. Proposed FIRST STEP: one still per people, for the user to judge
Three pixflux 64x64 south-facing pictures (transparent, forced Apollo palette), up to 3 tries each: **cap 9 generations (3 tries x 3 peoples), expected 3-6**. Shown on one sheet at x2 on the dark floor next to today's human, orc and dwarf warriors for scale and style. Nothing else is bought before the user picks.
