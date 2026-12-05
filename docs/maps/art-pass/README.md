# The maps' art pass: plan

The user's choice (5 December): **smooth shapes, one ink outline, flat
colours, pixel marks for places**, as in the Saltmouth redraw
(`docs/maps/art-a/`, way 2). This is the list of PRs to get every map
there, and the pictures of the first.

Rules kept through the pass: shared palette and the three fonts only (gaps
are named for UX, not filled by me); the 12 px floor on names; no rule,
number or id touched; each PR picture first; painted plates and drawn mark
sets are asked from Art through the manager.

## The PRs

| # | Map | What changes | Needs from others |
|---|---|---|---|
| 1 | **City plan** (Town view and plan page) | ground, sea, blocks, houses, streets, water, bridges, wall and story buildings redrawn flat with the ink line, in Night, Parchment and Shroud; the party's mark, the padlock and the "?" as 24 px pixel marks | UX: a deep sea tone for Night and a named tint per clan (see below) |
| 2 | **City plan, the small things** | lanterns, stalls, trees, boats, fields and the hour's wash brought back in the new style; the holders' crests and the story pins as pixel marks; services' pins | Art: the mark set (party, lock, unknown, crest, pin, services) to replace my placeholders |
| 3 | **Room and place plans** | walls, floor, doors and furniture with the same ink and tones; the same party mark | none expected |
| 4 | **World chart, flat** (the full map, the epilogue map) | land, sea and coast flat with the ink line; relief, forests and peaks as flat marks; roads as inked bands; towns, seats and features as pixel marks | Art: town, seat, village, keep and feature marks |
| 5 | **The globe** | the ball's skin made from PR 4's chart; its light as two flat tones instead of a soft shade; weather veil as flat bands or dropped (a picture decides) | none expected |
| 6 | **Layers and legend** | the Clans, Standing and climate layers as flat tones with inked borders; the legend and layer picker in UX's frames | UX: the frames and chips |

Order: 1, 2, 3 (the town level is finished before the world), then 4, 5, 6.
Each is one PR with its own version; 2 and 3 can swap. A real-device timing
is owed before PR 4 (the chart is the heavy painter); PR 1 measured no
slower than today in the test runner (`docs/maps/art-a/timings.txt`).

## Batches (the user's ask of 5 December: fewer, bigger releases)

The six parts ship as **two PRs**, not six:

- **Batch A, the town level:** parts 1, 2 and 3 (city plan, its small
  things, room and place plans). One thing to test by hand: walk a town
  from its plan down into a room.
- **Batch B, the world level:** parts 4, 5 and 6 (chart, globe, layers and
  legend). It stays apart because the chart is the heavy painter and needs
  its device timing, and because it waits on Art's place marks.

Batch A can ship with my placeholder marks if Art's set is not ready, and
take Art's marks in batch B.

## PR 1 in pictures

`pr1-city-plan-three-looks-360.jpg`: Saltmouth at 360, today beside new,
the Town view and the plan page zoomed in, for Night, Parchment and Shroud.
Drawn by the real painter on the scratch branch (`claude/maps-2`).

**Tones used** (shared palette):

| | Night | Parchment | Shroud |
|---|---|---|---|
| land | `28282E` | `E8E0C8` | `18121C` |
| sea | `2C2044` | `B79C6E` | `000000` |
| town ground, streets | `4E4B47`, `62687C` | `FAF2DA` | `3B3743`, `62687C` |
| shut block | `3B3743` | `CFC4AE` | `28282E` |
| roofs | `483634` | `D6B480` | `4E4B47` |
| water | `2D528A` | `6896C7` | `464C5A` |
| ink | `0A0807` | `0A0807` | `0A0807` |

**Known in these pictures, to settle in the PR:**
- The party's mark is gold in all three looks; it should take each look's
  own mark colour (red on Parchment, violet on Shroud).
- A held district's tint is the clan's hue mixed 40 % into the block tone:
  not a palette colour. **For UX:** a named dark and light tint per clan,
  or agreement that the mix is the rule.
- **For UX:** Night has no deep sea tone in the shared palette (`2C2044`
  indigo stands in for today's dark teal); Parchment's sea (`B79C6E`) is
  the nearest sand and reads heavy.
- Lanterns, stalls, trees, boats and the hour's wash are absent until PR 2;
  PR 1 would ship without them unless the user prefers 1 and 2 together.
- The crests and pins are still today's.

**How it would ship:** the new drawing replaces today's for everyone (no
switch), since two styles side by side is what the pass is meant to end.
Say if a switch in the map-look settings is wanted instead for a release.
