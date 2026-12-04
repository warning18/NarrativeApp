# Hero doll figures (Dec 2026)

User: choose the Tower hero like a doll (people x calling), idle east 48x48, same palette. Peoples: dwarf, elf, human, orc, voidkin; callings: warrior, mage, rogue, cleric, ranger. Human = the existing 5 calling figures; dwarf and orc bases exist. Cap 55 gens; waves Elf, Dwarf, Orc, Voidkin, a board after each.

## Wave 1, Elf (4 Dec)
Base: `create_character` pro, `style_character_id` Starter hero, hero palette, 48 px, side view: 10 gens (`art/pixellab-hero-doll/base.py`, raw in `raw/elf_zip/`). Callings: `create_image_pixflux` img2img from the base's east frame, strength 130, hero palette forced, seed 161: 5 gens (`dress.py`). Files: `art/pixellab-hero-doll/wave1/elf_<calling>_idle_east.png` (48x48). Board: `docs/art/boards/hero-doll-elf.png`. Wave 1 cost: 15 gens (the base and five first tries).
