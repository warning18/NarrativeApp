# Hero idle and walk animations: plan (Art, 5 Dec 2026). No generation yet.

## What PixelLab offers (checked with `animate_character` / `get_character`)
- **Template mode**, the cheapest and the one the existing hero walks came from: `animate_character(character_id, template_animation_id=...)`, **1 generation per direction up to a ~92 px canvas**; our figures are 48 px, so 1 gen per direction per clip. The clips every one of our characters lists: `breathing-idle` (**4 frames**), `fight-stance-idle-8-frames` (8 frames, a weapon-ready stand), `walking` (**6 frames**, the same clip as the existing walks), `walking-8-frames`, `walking-4-frames`. Pass `directions=["east"]` (or `["east","west"]`) to pay for only those.
- No palette option in template mode: frames come back in the character's colours (the hero palette) and I snap them to the hero palette in code, as for the existing walks (`tool/gen_hero_walks.py`).
- Fallbacks if a template looks stiff on a figure: pixminimax or v3 with a written motion, 1 gen per direction at 48 px, a re-roll at the same price.
- Size: frames are 48x48 like the stills, the feet on the last row (the existing `heroes/<name>_walk_*.png` strips: 48 x 48 per frame).

## Which directions
- **Idle:** the facing the screens use is **east** (`<name>_idle_east.png`); a **west** idle only where a screen shows the hero facing west.
- **Walk-in:** a hero walking in from the side to its spot: **east** (entering from the left). A west walk only for a right-side entrance. Existing walks have both; a west clip can also be the east clip mirrored (it flips the weapon hand, so it is a cosmetic compromise).

## Who has what today
- **Human row (5 callings):** the user's PixelLab "Hero" states have **walk east and west already** (6 to 9 frames, art/hero-walks, wired as `<name>_walk_east/west.png`), but **no idle**: they need only the idle.
- **The 20 new figures (elf, dwarf, orc, voidkin, 5 callings each; the elves with weapons)** are PixelLab characters (v3, 8 directions), listed in `art/pixellab-hero-doll/jobs_turn.json`: they have neither clip.

## Cost (generations; retries add about 30%)
| Tier | Per new figure | 20 new | Human row (idle only) | Total | With retries |
|---|---|---|---|---|---|
| **Lean**: idle east + walk east; west by mirroring | 2 | 40 | 5 (idle east) | **45** | about 58 |
| **Balanced**: idle east + walk east + walk west | 3 | 60 | 5 | **65** | about 85 |
| **Full**: idle east + west, walk east + west | 4 | 80 | 10 | **90** | about 117 |

**Proposed cap: 65** (the balanced tier, retries included only up to the cap; anything over it asked first), or **45** for the lean tier. The sample below is separate.

## One-hero sample (so the user can approve before the batch)
1. **Human warrior** (the route for the human row): idle east: `breathing-idle`, east only, **1 gen**. (The walk already exists.) A west idle, if wanted: **+1**. Exact cost: **1 gen** (2 with the west).
2. **Elf warrior** (the route for the 20 new figures; id `881442c2-c301-4b3f-8bf9-3df7163a9886`): `breathing-idle` east (1) + `walking` east (1) + `walking` west (1) = **3 gens**.
Sample total: **4 gens** (5 with a west idle), no more than 6 with one retry each. Deliverable: a board and GIFs of the idle and the walk, next to the current walk strip, in the hero palette, 48x48 frames.

## Palette and size
Apollo / hero palette snap after the clip (as the stills and the walks); 48x48 frames, feet on the last row; 4 idle frames at about 3 to 4 fps (ping-pong to 6 for a softer breath), 6 walk frames at 8 to 10 fps. UX wires the strips (the same layout as `<name>_walk_east.png`: frames side by side).

## Sample result (5 Dec 2026): 4 gens, no retries
Board `docs/art/boards/hero-idle-walk-sample.png`; strips and GIFs `art/pixellab-hero-anim/final/` (48x48 frames, hero palette snap): `human_warrior_idle_east` (4 frames; the human warrior is the game's state `Hero_basic_warrior`, character `706d0ba1-b659-48df-b47e-caede4b5fec4`), `elf_warrior_idle_east` (4), `elf_warrior_walk_east` (6), `elf_warrior_walk_west` (6), and today's human walk for comparison.
Findings: the idle is a small breath and sway, readable and in the same size and palette; the walk is a normal 6-frame cycle. **Drift:** the template clips redraw the figure, so the elf warrior's outfit differs from the still and between directions (white shirt in both, but the east legs are green and the west legs red); the human warrior's idle is darker than the still. The existing human walks drifted less because the user picked them state by state. A fix to test (not done, over the cap of 6): skeleton-v3 mode (colours hold closer to the still), 2 to 4 gens per direction, on the elf warrior east first.

## Skeleton-v3 test (5 Dec 2026): elf warrior walk east, 3 gens
`animate_character(mode="skeleton-v3", template_animation_id="walking", directions=["east"])`: **3 gens per direction** (the cap was 4). Frames come back at 80x80 and are cropped to 48x48 with the feet on the last row (`art/pixellab-hero-anim/final/elf_warrior_walk_east_skel.png`, `.gif`; board `docs/art/boards/hero-walk-skeleton-test.png`). Findings: (1) **colours hold much closer to the still** (white shirt, dark trousers, brown boots, as the still; the template walk had purple or black legs and orange shoes); (2) **the weapon**: the sword is only a tiny blade at the hip in the still and it is barely visible in the skeleton walk (a small grey tip near the knee in some frames); neither walk shows it clearly. Cost to batch with skeleton-v3: 3 gens per direction instead of 1.
