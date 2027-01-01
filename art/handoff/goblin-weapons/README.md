# Goblin weapons: files for UX-2 (claude/art)

96x96 palette PNGs, same scale for the seven pictures of one weapon, foot of the mass on row 92 (rows 93-95 transparent), centre column 48. Part 4 = the complete weapon (the weapon the player assembles at 4 parts).

| weapon | parts 1-7 | 16 px icon of part 4 |
|---|---|---|
| Boom Hammer | `art/handoff/goblin-weapons/boom_hammer_slab/parts7_stone/boom_hammer_part_1..7.png` | `art/handoff/goblin-weapons/icons16/hammer_icon_16.png` |
| Auto-Crossbow | `art/handoff/goblin-weapons/stills4/crossbow_parts7/crossbow_part_1..7.png` | `art/handoff/goblin-weapons/icons16/crossbow_icon_16.png` |
| Stink Bomb | `art/handoff/goblin-weapons/stills4/bomb_parts7/bomb_part_1..7.png` | `art/handoff/goblin-weapons/icons16/bomb_icon_16.png` |
| Healing Machine | `art/handoff/goblin-weapons/stills4/machine_parts7/machine_part_1..7.png` | `art/handoff/goblin-weapons/icons16/machine_icon_16.png` |
| Ink Pump | `art/handoff/goblin-weapons/stills4/pump_parts7/pump_part_1..7.png` | `art/handoff/goblin-weapons/icons16/pump_icon_16.png` |

35 part files in all. Blow clip of the Boom Hammer (160x128, impact held 250 ms): `art/handoff/goblin-weapons/boom_hammer_slab/blow/` (v3: `boom_hammer_blow_v3.gif`, frames `v3_f00..16.png`, icon of the impact `v3_icon_impact_160x128.png`). Clips of the other four weapons and the shared backfire are not made yet (they wait for the user's word).

## Clips on the Galleries floor (160x128, effect + approved weapon; GIFs shown x2), `clips/`
`boom_hammer` (see boom_hammer_slab/blow/), `auto_crossbow_volley.gif` (by hand), `stink_bomb_cloud.gif` (generated cloud, recoloured), `healing_machine_steam.gif` (by hand), `ink_pump_jet.gif` (by hand); shared backfire `backfire_small.gif`, `backfire_medium.gif`, `backfire_large.gif`. Each with `_sheet.png`, `_f<n>.png`, `_impact.png`. `clips/five_impact_sheet.png` = the five impact frames and their 16 px icons (`icons16/impact/<weapon>_impact_icon_16.png`).
