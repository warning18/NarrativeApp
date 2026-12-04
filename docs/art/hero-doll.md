# Hero doll figures (Dec 2026)

User: choose the Tower hero like a doll (people x calling), idle east 48x48, same palette. Peoples: dwarf, elf, human, orc, voidkin; callings: warrior, mage, rogue, cleric, ranger. Human = the existing 5 calling figures; dwarf and orc bases exist. Cap 55 gens; waves Elf, Dwarf, Orc, Voidkin, a board after each.

## Wave 1, Elf (4 Dec)
Base: `create_character` pro, `style_character_id` Starter hero, hero palette, 48 px, side view: 10 gens (`art/pixellab-hero-doll/base.py`, raw in `raw/elf_zip/`). Callings: `create_image_pixflux` img2img from the base's east frame, strength 130, hero palette forced, seed 161: 5 gens (`dress.py`). Files: `art/pixellab-hero-doll/wave1/elf_<calling>_idle_east.png` (48x48). Board: `docs/art/boards/hero-doll-elf.png`. Wave 1 cost: 15 gens (the base and five first tries).

## 8-direction test (4 Dec 2026): elf warrior
The user wants to spin the figure with a finger (8-direction turntable). `create_character` pro with a rotation costs 10 gens per figure; instead: (1) dress the base's SOUTH frame with the calling by pixflux img2img (1 gen), (2) `create_character` mode v3 with that south frame as `reference_image_base64` (v3 takes it as south, so it must face the viewer) and optionally `direction_images` for a direction already approved (the elf warrior's east): 1.0 generation for all 8 directions at 48 px. Result: `art/pixellab-hero-doll/raw/elf_warrior_v3/Idle/rotations/*.png`, board `docs/art/boards/hero-doll-turntable-test.png`: 8 consistent directions, same hair, plates and belt. 2 gens for the test (total 17 of 55). The dwarf and orc bases already have all 8 directions (`art/pixellab-npc-export/<NN>_hero_*/native48/`).
