# Hand-off to UX: hero idle and walk animations (5 Dec 2026)

Board: `docs/art/boards/hero-idle-walk-all.png` (25 figures: idle frames, then walk frames). GIFs: `art/pixellab-hero-anim/final/gifs/`. Frames are strips of 48x48 cells side by side, hero palette, transparent, the feet on the last row, the figure in the middle (the same layout as `assets/visuals/heroes/<name>_walk_east.png`).

**Files** (`art/pixellab-hero-anim/final/`), `<people>_<calling>` with people = human, elf, dwarf, orc, voidkin and calling = warrior, mage, rogue, cleric, ranger (human = the five calling figures):
- `<people>_<calling>_idle_east.png`: **4 frames** (breathing and sway), all 25 figures. Timing about 180 ms per frame, looped (ping-pong to 6 for a softer breath if wanted). A west idle is the mirror of the east.
- `<people>_<calling>_walk_east.png`: **6 frames**, the 20 figures of elf, dwarf, orc and voidkin; about 100 ms per frame, looped while the hero walks in from the left to its spot. `_walk_west.png` is the east strip mirrored (the weapon hand flips: cosmetic).
- The human row's walks already exist in `assets/visuals/heroes/<calling>_walk_east/west.png` (6 to 9 frames, the user's pick state by state); only their idle is new.

**Notes:** the walks use PixelLab's skeleton-v3 mode, which holds the colours closer to each figure's still than the plain template; weapons are small in 48 px and show only in some frames (as in the stills). The elf cleric keeps the turntable without a mace. Nothing here changes a still or the turntable. I change no code.
