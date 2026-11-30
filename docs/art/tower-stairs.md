# Tower fight backgrounds: one staircase per band (30 Nov 2026)

User direction: each band is a different staircase, no weather painted in (weather is drawn by code), the dice floor matches its staircase. Same size, 13-colour ink palette (the one of today's plates).

Method: `create_image_pixflux`, 180x320 scenes and 180x100 dice plates, the 13 colours forced (`color_image_base64`), snapped, shown at x2 (360x640 and 360x200). Scripts: `art/pixellab-tower-stairs/gen.py`, `improve.py`, `gen_dice.py`, `fetch.py`. Status log: `art/pixellab-tower-stairs/STATUS.md`.

| Step | Gens | Notes |
|---|---|---|
| Concept (3 scenes) | 3 + 2 retries | seed 61 then 62; band 1 and 3 first tries drew an outside tower |
| Stray | 5 | my script error (gen.py imported with no main guard, seed 300); unused, in `raw/stray_*` |
| Improve | 6 | img2img from the concepts, strength 300 (3) then 200, seed 63/64 (3) |
| Detail, bands 2 and 3 | 4 | strength 130 seed 65, then 70 seed 66 |
| Band 2 hall retry | 1 | strength 60, seed 67 (walls, carpet, sconce, statue, rubble) |
| Dice plates | 3 | seed 71, one try each, first try kept |
| **Total** | **24 (+ 5 stray = 29)** | wait: stray is included in the 29 |

Running total of the stairs work: 29 gens including the 5 stray (3 + 2 + 5 + 6 + 4 + 1 + 3 = 24 is without them; with them 29).

Code edits: band 3 clouds, banner text and a small figure painted out; palette snap. Prompts are in the scripts.

Files: `art/pixellab-tower-stairs/final/` (concept, improved, detailed, final), `handoff/fight_band{1,2,3}_{scene,dice}.png` (target names in `assets/visuals/tower_ink/`). Boards: `docs/art/boards/tower-stairs-{concept,improved,detailed,final,dice}.png`.
