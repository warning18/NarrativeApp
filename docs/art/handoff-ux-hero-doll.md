# Hand-off to UX: the hero doll figures (4 Dec 2026)

20 figures, 4 peoples x 5 callings, each in **8 directions**, 48x48, hard alpha, the hero palette, for the doll's turn gesture (drag to spin).

**Files:** `art/pixellab-hero-doll/turntable/<people>_<calling>/<direction>.png`, `people` = elf, dwarf, orc, voidkin; `calling` = warrior, mage, rogue, cleric, ranger; `direction` = south, south-east, east, north-east, north, north-west, west, south-west (clockwise from the viewer). Each figure also has `<people>_<calling>_idle_east.png` (its east frame, for the fight and the heads). Suggested bundle name: `assets/visuals/hero_doll/<people>_<calling>_<direction>.png`.

**Human row** (not in this folder, they already have 8 directions): the existing heroes' native frames in `art/pixellab-npc-export/<NN>_hero_*/native48/<direction>.png`: warrior `27_hero_hero_basic_warrior`, mage `14_hero_hero_mage`, rogue `12_hero_hero_rogue_basic`, cleric `05_hero_cleric`, ranger `11_hero_rogue_starter` (these are the same frames as `assets/visuals/heroes/<calling>_idle_east.png`). The bare dwarf (`01_hero_no_armor_and_no_shie`) and orc (`04_hero_orc_starter`) are the bases.

**Turn order:** south at the front, then rotate; at 45 degrees per step. Draw at whole scales, `FilterQuality.none`.

**Boards:** `docs/art/boards/hero-doll-{elf,dwarf,orc,voidkin}-turntable.png` (one row per calling, 8 directions each).

**Known flaws (cap reached, not retried):** the elves' sword and mace and the orc warrior's weapon do not show (only the ranger's bow shows); the dwarf cleric has no mace; the orcs read slimmer and more goblin-like than the stocky orc base; the voidkin all have long black hair and horns (the base is more female-looking); the elf rogue and ranger are greener than the human row. The elves' weapons redo is not approved yet.

## Update (4 Dec 2026): the elves with weapons
`art/pixellab-hero-doll/turntable_weapons/elf_<calling>/<direction>.png` and `elf_<calling>_idle_east.png` (calling = warrior, mage, rogue, cleric) replace the same four elves in `turntable/` (the ranger is unchanged). Board: `docs/art/boards/hero-doll-elf-weapons-turntable.png`. Weapons: the warrior's sword at the hip (most views), the mage's flame-tipped staff (all views), the rogue's dagger (front views only); the cleric still has no mace (three tries failed). The warrior's shirt is lighter than before.
