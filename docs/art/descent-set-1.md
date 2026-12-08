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

## Redo and the animated Gardener (5 Dec 2026): 33 of 35 gens in total
- **Redo, 4 gens:** Gardener plate (a round chamber grown through with roots, seed 221), jaguar (dark panther-like, seed 321) and howler (black fur and beard, seed 321): all three replaced the first versions. The Gardener plate was a round vignette on near-black, so its corners are **filled by code** (`fill_gardener.py`: the picture folded back from the circle, darkened, snapped to the plate palette), 0 gens. Board `docs/art/boards/descent-redo.png`.
- **Waking finger:** the redo (seed 321) came back as a hooded figure, and a last try (1 gen, seed 331, "a giant stone finger rising from the earth") as a pale stone column. **The first version (a grey pillar with moss) stays.** The finger does not read clearly as a finger; a code-drawn finger would be the next step.
- **The Gardener figure, 4 gens:** v3 character from text at 48 px, 8 directions (2 gens, id `6c781ebf-86d6-4213-bba4-0ff1bce5e20f`): an old hunched gardener, a root-woven hood, a beard of roots, an amber lantern on a staff. East idle, 4 frames (template breathing-idle, 1 gen). East walk, 6 frames (template walking, 1 gen; skeleton-v3 is refused for a text-made character, no skeleton). West mirrored. Files `art/pixellab-descent/handoff/gardener/`: `gardener_<8 directions>.png` (48×48), `gardener_idle_{east,west}.png` (192×48), `gardener_walk_{east,west}.png` (288×48), and GIFs. Apollo snap, hard alpha. Board `docs/art/boards/descent-gardener.png`.
- Notes: the walk frames are slimmer than the idle and the face is smaller (template walk); UX can lock the head to frame 0 of the idle as it did for the heroes. Two gens left of the cap, unspent.
