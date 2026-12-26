# Tower Stats and Gear sheets with PixelLab art (mocks only, nothing wired) (6 Dec 2026)

User (playing v2.10.207, mage, floor 10): "Review stat pop-in with pixel lab art" and "Improve gear interface with pixellab art like for skill and improve size of the player in the middle". Read from `lib/screens/tower/tower_bookmarks.dart` on main; layouts stay UX's. Boards (412 wide, `docs/art/boards/`): `sheets-stats-mock.png` (today next to with-art), `sheets-gear-mock.png` (today next to with-art), `sheets-gear-bigger-hero.png` (with-art, hero 300 px next to a bigger 384 px hero, a mock only).

## What each screen needs
**Stats sheet today:** a black panel with a slate border; four outline chips (HP, level, armour, damage) with stock Material icons; the 8-ability radar with the 24 px stat icons; nudge pips (squares).
- By code (0 gens): the panel and chip frames (the card plates and frames), gem-shaped pips, the title ribbon (`levelup/ribbon.png` exists).
- PixelLab: 4 chip icons (heart, shield, sword, level wreath) 16 px, and a round stone medallion behind the radar (96 px).
**Gear sheet today:** the hero (the old 48 px Level Up sprite at 300 px) in the middle, six 64 px slot tiles in a ring (a dark box with a coloured border; an 'empty' word in empty ones), an item card below.
- By code (0 gens): slot tiles from `assets/visuals/cards/plate_{common..legendary}.png` (40×40 rarity frames) at ×1.6; empty-slot silhouettes `assets/icons/glyphs/slot_*.png` (white, tinted slate); the item card frame; the bigger hero (the new hero idle strips at ×8 = 384 px instead of 300).
- PixelLab: a stage backdrop (a stone alcove with a pedestal, 180×320, drawn ×2.29 across the panel).

## Cost: 6 gens, all first tries (cap 10)
`art/pixellab-sheets/gen.py` (seed 901): icons `hp`, `armour`, `damage`, `level` (`create_image_pixen` 16 px), `medallion` (`create_image_pixflux` 96 px, transparent, Apollo forced), `alcove` (`create_image_pixflux` 180×320, Apollo forced). Raw `art/pixellab-sheets/raw/`; mock script `mock.py`.

## Notes
- Chip icons: HP heart red, armour grey shield, damage steel sword with a gold guard, level a gold star in a green wreath.
- The alcove is lit and calm in the middle; its pedestal is where the hero stands, so the bigger hero fits (the pedestal is about 95 px wide in the panel at ×2.29, the hero 384 px tall is wide enough to look right).
- Honest notes: the mock uses stand-in text and stand-in items (iron cap, staff, worn boots); the radar polygon and spokes are drawn by code, UX's real radar stays; the bigger hero at ×8 is bigger than the sprite's native pixel grid of the Tower (×2) and reads chunky; the Level Up hero sprites are the old art, so a hero from `heroes/anim` is used in the mock.
Approved by the user (6 Dec 2026), hero size unchanged; handed to UX in `docs/art/handoff-ux-sheets.md` (files `art/pixellab-sheets/handoff/`, Apollo snap). Set closed at 6 of 10 gens.
