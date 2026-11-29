# Hand-off to UX: Tower art, wiring only (Art, 29 November 2026; from the Tower art audit)

All files exist already; nothing here costs a generation. Source: `docs/art/tower-art-audit.md`.

## 1. Foe and hero frames (the figures)
`art/pixellab-boss-rotations/handoff/<id>_{south,north,east,west}.png` (native frames: 48 x 48 for the new dark characters, 60 x 60 for rat_matriarch, claimant_morrow, white_admiral, void_sovereign, plague_hound and the older foes).
Suggested destination `assets/visuals/fighters/<id>_idle_{west,east,south,north}.png` plus a line in `_enemySprites` (frame size 48 or 60 in `_enemyFrames`). The fight uses west for the foe (facing the hero); south and north are for the boss scene (the boss south, the hero north).
- **Foes with no sprite today (add the line):** smuggler_captain, kroll_the_branded, hollow_court_inquisitor, knell_keeper, horn_taker, strand_colossus, glass_shepherd, white_admiral, tear_spawn (the tear herald as a stand-in), void_manifestation, inquisition_penitent, cultist_acolyte, void_wisp (the last two exported today).
- **Foes wearing another's sprite (repoint the line):** inquisition_legate (now `watchman`), claimant_morrow (`knight_cape`), dock_overseer (`pole_arm`), hollow_court_zealot (`hooded_merc`, the Inquisition Warden character), purifier_vell (`hooded_merc`). brine_jack stays on `spear_merc` (it has no character).
- **Heroes:** `art/pixellab-boss-rotations/handoff/<hero>_{north,south}.png` for warrior, mage, rogue, cleric, ranger, dwarf, orc (48 x 48); suggested `assets/visuals/heroes/<hero>_idle_{north,south}.png`.

## 2. Heads: one canvas
`art/pixellab-tower-stage/heads/<id>.png`: **47 heads on one 32 x 24 canvas**, the head cropped from the full character's west frame (the top 36 percent, native pixels, bottom-centred, no scaling), so they fill a head slot at one scale. 34 are re-cropped from a character (including claimant_morrow, knell_keeper, purifier_vell, glass_shepherd and wreck_scavenger, which have a head of their own at last, so the borrowed-icon heads can go; **brine_jack has none**), 13 are the existing small NPC and keeper crops moved onto the same canvas. The other 33 heads in `assets/visuals/heads/` are the old hat blobs of foes that have no full character: left as they are. The list is in `_report.json`; sheet `docs/art/boards/heads-recrop.png`. Replace or add them in `assets/visuals/heads/`.

## 3. Icons the Tower can use now
`art/pixellab-tower-stage/icons/`: `potion_minor`, `potion_major`, `potion_bundle`, `antidote`, `salve`, `marks` (the ash paper scrap), `fate_coin` (32 x 32, the same files as `assets/icons/items/`). Use them in place of `Icons.science` (spoils) and `Icons.local_pharmacy` (the bundle card), and for the coin chip: `fate_coin.png` for the coin, `marks.png` for marks, instead of the gold disc and the pale square.

## 4. Cut-paper dice
`art/pixellab-tower-stage/dice/die_d{4,6,8,10,12,20}_cutpaper_44.png` (44 x 44, blank faces: the pips and numbers are drawn by the game, as with the bone dice). Suggested `assets/visuals/dice/`. Only the 44 px size was made; for the old 40 px slot scale in the game or use 44. They replace the colour bone dice on the cards (`towerCardIcon`).
