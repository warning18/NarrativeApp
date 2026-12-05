# The Green Descent, set 1: plates, node icons, foe icons, weather (5 Dec 2026)

From Narrative's `docs/proposals/descent-lore.md`. Palette: the Tower's ink greys, four muted greens and one amber (plates); Apollo snap (icons). Nothing wired.

**Cost: 24 gens of the cap 35** (6 plates + 13 icons and sprites first pass + 5 retries). 11 left, of which about 6 for the animated Gardener (not started, waiting for the Manager's go on this board).

| Group | Files (`art/pixellab-descent/handoff/`) | Size | Notes |
|---|---|---|---|
| Plates (6) | `plates/descent_{hall,rootstair,nave,hand,cistern,gardener}.png` | 180×320 (shown ×2 like the Tower scenes) | Overgrown Hall, Root-choked Stair, Flooded Nave, The Titan's Hand, Glow Cistern, the Gardener's chamber (a round well-chamber with a lantern; the roots are less visible than the lore says). All first tries (seed 201), 6 gens. |
| Map node icons (4) | `nodes/node_{hazard,boss,fork,descent}_16.png` | 16×16 | hazard (thorn vine on stone), boss (a pale mask with a leaf crown), fork (a Y). `descent` (stairs down with an amber arrow) is drawn by code: PixelLab's two tries were unreadable. The other node kinds reuse the Tower door signs (event, market, rest, elite, shrine, cache). |
| Foe icons (7) | `foes/{howler,jaguar,strangler_fig,moss_warden,stone_sentinel,waking_finger,gardener}.png` | 32×32, transparent | the dark recipe of the Tower foe icons. Jaguar and waking_finger are second tries (seed 311). Howler shows one monkey bust with a troop around it; strangler_fig reads as a root creature. |
| Weather (2) | `weather/drip_16.png`, `weather/spore_16.png` | 16×16 | drip by PixelLab (second try). Spore is drawn by code (a few pale green specks): PixelLab drew a frog twice. |

Board: `docs/art/boards/descent-set-1.png`. Scripts: `gen.py` (plates), `gen2.py` (icons), `fetch.py`, `post.py`; jobs in `jobs.json`, `jobs2.json`; raw in `raw/`.
Honest notes: node_descent and spore are code sprites; the plates carry no weather, no people, no text. The Gardener plate is the weakest match to the lore.
