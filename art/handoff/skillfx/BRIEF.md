# Painted skill effects: hand-off to UX-2 (HELD until the user approves the full set)

Files: `strips/fx_<name>.png` (9 frames, frame 0 = the still, frames 1-8 the animation; 64x64 per frame for the families = 576x64, 96x96 for the showpieces = 864x96), hard alpha, Apollo palette, no outline lines. `skill_map.json` maps every skill the hero can use (143) and spell (17) = 160 to an effect: `{"effect": "<name>", "element": ..., "target": "hero|foe", "tier": ...}`. Enemy-only skills (23) are not covered.

## Effects (37 painted sequences)
- Showpieces (96x96): `giant_foot` (still `fx_...` is a code-motion piece: use `final/b1/giant_foot_cutsign.png` falling from the top of the stage onto the foe, painted `dust` puffs left and right, a white flash and a 3 px shake on landing), `ruined_foot` (a still `fx_stonefoot_still.png`; it does not move: its shadow grows on the foe and strikes), `sigil_strike` (the `sigil` strip over the hero, then `burst` on the foe), `hand` (Open Hand, blood-ink, never gold), `roots` (Gardener roots, anchored at the foe's feet), `meteor`, `void`, `lightning` (white flash on frames 1 and 3), `arrows` (`fx_arrows_still.png` falls from the top, lands with a dust puff), `blade`, `first_lantern_flame` (the `flame` strip, anchored at the hero's feet), `frost`, `fireball_burst` (`fireball_comet` flies from the hero to the foe in an arc over 4 frames, then `burst` at the foe), `dust`, `burst`.
- Families (64x64): `slash` (the basic strike's crescent), `heavy_slash`, `impact`, `pierce`, `bolt`, `heal`, `radiance`, `shield`, `stone_shield`, `shout`, `shadow`, `smoke`, `drain`, `wind`, `whirl`, `splash`, `mana`, `poison`, `claw`, `quake`, `volley`.
- Placement used in the previews: scale x2.2 to x2.6 (nearest), centred on the foe (or on the hero for `target: hero`), played at 110 ms a frame. Previews: `docs/art/boards/skillfx-*.gif` (the real stage, from UX-2's round-animations shots).

## Dropped (user, 8 Dec: "Attack bonfire is weird, remove it")
The `flame` and `holy_fire` families (they read as a campfire under the foe) are not in the set. Flame skills use `fireball_burst` (comet + burst), holy-fire skills use `radiance` with `tint: fire_warm` (the Fire ramp below on the gold rays). The batch-1 `first_lantern_flame` (a tall single flame over the hero) stays, for cleric_second_dawn and wrath_of_dawn only; drop it too if it reads as a bonfire.

## Tint per element (families only; the showpieces keep their painted colours)
The families are painted in their own colours. To reuse one for another element, map the strip's luminance (4 levels: shadow, mid, light, core) to the element's ramp, as the existing code does for the grey masks:
| Element | Shadow | Mid | Light | Core |
|---|---|---|---|---|
| Fire | 5A1A14 | C4421C | F08A2A | FFE9A0 |
| Water | 14305A | 2A62A8 | 5AA6E0 | E0F4FF |
| Ice | 2A4A6A | 5A8AB0 | A8D8F0 | F4FCFF |
| Electricity | 1A2A5A | 3A5ADC | 8AB4FF | F4F8FF |
| Earth | 2A2418 | 5A4A2A | 8A7A4A | D8C890 |
| Wind | 2A4A3A | 5A8A6A | A8D8B0 | F4FFF4 |
| Light | 5A4A1A | C8A030 | F4D870 | FFFBE8 |
| Void | 14081E | 3A1A5A | 7A3AA8 | D8B8F0 |
| None | keep the painted colours | | | |

## Lore rules (Narrative)
No gods and no living Titans; the foot is a Highhearth giant's (cut sign) or a ruin that does not move; the hand is blood-ink, never gold (gold is the Dominion's); the Void and the Tear show shapes and absence, never a face. See `docs/art/skill-effects-plan.md`.

Cost: 101 of the 130-gen cap. Nothing here changes a number or an id: `vfx` in `skills.json` stays Core's.
