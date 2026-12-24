# Simple fight page: inventory of the figures (Art -> UX-2, 24 Dec, by code, 0 gens)
Board: `docs/art/boards/simple-fights-inventory.png` (every figure bottom-aligned on one red feet line, native pixels x4, label = canvas, ink height, feet row). Measured on `main`.

## The stage reference
Foes are drawn from the front (south view), the party from behind (north view); the feet line is at about y 301 of the 180x320 plate, sprites x2.

## Heroes (by calling and race, as the game draws them today)
- Back view (the fight page): `assets/visuals/hero_north/<warrior|mage|rogue|cleric|ranger|dwarf|orc>.png`, 48x48, figure 44 tall, feet row 43, canvas rows 44-47 empty. Elf, human and voidkin wear the calling's figure (`heroSpriteFor`), dwarf and orc their people's. All seven have the same canvas, height and feet row: nothing to fix, only the empty 4 rows under the feet (anchor the feet row 43, not the canvas bottom).
- Side view today: `assets/visuals/heroes/<same 7>_idle_east.png`, 48x48, 44 tall, feet row 43, facing east. Not needed on the new page.
- Not drawn: elf, human and voidkin have no figure of their own (they share the callings'); `heroes/anim/<race>_<calling>_idle_east.png` exist only as east strips.

## Allies (the six approved clan fighters, `art/handoff/clan-fighters/`, on claude/art)
Back view `<id>_north.png` and idle strips `<id>_idle_north_8f.png` (384x48, 8 frames, breath baked in, FoeBreath OFF), 48x48, facing away. Heights 43-45, feet rows 44-45: **1 to 2 px lower than the heroes (feet row 43)**. Anchor by the feet row, not the canvas bottom, or the allies stand 1-2 px low. Side view `<id>_east.png` also exists (not needed).
Missing: a hit/attack frame (no attack clips for allies); the Mire courtier's coat is plain green (flattened on purpose).

## Foes today (`assets/visuals/fighters/<name>_idle_west.png`, 49 files)
Side view only, facing west. Canvases 48x48 (32 files, feet row 45), 60x60 (10, feet rows 56-58) and 64x64 (7, feet row 56-59). So the feet line moves from 44 to 59 and the figure height from about 40 to 50: **the feet row must be read per sprite**, as `_enemyFrames` does. None has a front view except the ones below.
## Foes that already have a front view
- `assets/visuals/boss_south/<name>.png` (60x60, with `_idle_8f`/`_attack_8f` for the main ones): brine_jack, claimant_morrow, dock_overseer, glass_shepherd, hollow_court_inquisitor, hollow_court_zealot, horn_taker, inquisition_legate, inquisition_penitent, knell_keeper, kroll_the_branded, plague_hound, purifier_vell, rat_matriarch, smuggler_captain, strand_colossus, tear_spawn, void_manifestation, void_sovereign, white_admiral.
- Handed over by Art, not yet wired: `art/handoff/foes-six/` (bone_sexton, drowned_pilgrim, hollow_reflection, void_hound, 8 directions), `foes-pro/` (catacomb_ghoul 48, unmade_knight 64), `slum-thug/`, `descent-foes/` (13 Descent stills, 4 with idle and attack clips).
## Foes with ONLY a side view (no front view): 25
aurel_vane, axe_soldier, cultist_acolyte, den_bouncer, den_looter, hooded_merc, hunter, inquisition_soldier_02, inquisition_soldier_03, inquisition_warden, iron_golem, kelda, knight_cape, low_angel, low_demon, pole_arm, rat, sable, sedge_returned, spear_merc, street_bandit, void_wisp, watchman, white_soldier, wreck_scavenger.
For these the fight page must either keep the west frame turned toward the hero, mirror it, or Art draws a front view (one generation each by image-to-image: not asked; 25 figures is above 30 gens, so it needs the user's go).

## Out of scale / to watch
- Heroes and allies stand 44 px tall (feet row 43-45); our side-view foes 40-50 px; the 60/64 canvases are drawn at about 0.92 (hunter) or by `_enemyFrames`: compare on the board.
- Facing: heroes east (north on the new page), foes west (south on the new page); the allies are drawn for the back view only.
- Canvas: do not anchor by canvas bottom: heroes leave 4 empty rows, foes 2, the 60/64 sprites 1-4.
