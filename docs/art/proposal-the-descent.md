# Proposal: art for "the Descent" (jungle-overgrown titan ruins, branching map)

Estimate only, nothing generated. Style: game style, Apollo palette (`docs/art/palette-apollo.md`), picture first for each category. Costs are generations (gens) from the Tower sets (plates and icons are 1 gen each; retries add about 35%).

| Category | Items | Gens (no retry) | With retries |
|---|---|---|---|
| Backgrounds (plates) | 8: overgrown hall, root stair, flooded nave, collapsed gallery/bridge, statue garden (titan hand), spore grotto, sunken vault, boss arena | 8 | 11 |
| Map node icons (16-24 px) | 10: fight, elite, event, rest, shrine, cache, market, hazard, boss, descent stair | 10 | 13 |
| Foe icons | 10 foes (jungle beasts, ruin guardians, titan relics) + 1 boss icon | 11 | 15 |
| Boss plate | 1 | 1 | 2 |
| Weather and particles | 5: spores, drip, fireflies, mist strip, falling leaf/vine | 5 | 7 |
| **Total** | | **35** | **about 48** |

Reuse: event, market, rest, elite, shrine and cache door signs already exist (Tower, 16 px, `art/pixellab-doors/handoff16/`) and could be tinted by code, so the node row can fall to 4 new icons.

## Cheaper minimal set
| Category | Items | Gens | With retries |
|---|---|---|---|
| Backgrounds | 5 (hall, root stair, flooded nave, vault, boss arena) | 5 | 7 |
| Node icons | 4 new (hazard, boss, descent stair, fork), the rest reused | 4 | 5 |
| Foes | 6 icons + boss icon + boss plate | 8 | 11 |
| Weather | 2 (spores, drip) | 2 | 3 |
| **Total** | | **19** | **about 26** |

Not included: full foe figures with animation (about 6 gens each, see the hero batch), event vignettes (Tower Part 2 precedent: about 1 gen each), new NPCs.
Process: Narrative's list of places and foes first, then a picture board per category, then a go and a cap from the Manager before any generation. UX wires the files.
