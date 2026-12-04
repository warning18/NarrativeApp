# Tower: the floor-arrival pop-in (picture first, no code)

User's request (via the Manager): arriving on a Tower floor shows a pop-in
with the floor and what it does to the fight ("Floor 2: Ambushed! Foes strike
first"), Elite, the weather line, any Heat or rule effect. Picture:
`docs/ux-shots/round-floor-arrival/floor-arrival-360.png` (real 360 floors,
the pop-ins drawn on them; no new art: the warning glyph for the ambush, the
rival's crossed swords for the Elite, the weather icon, the boss star, the
Heat flame).

## What it does
- **A floor with effects** (an ambush, an Elite, weather, a hex, an affix, a
  Heat or rule effect, a warden or a boss): a pop-in over the dimmed floor, the
  band and the floor's name, then one row for each effect: its glyph, a short
  title, one sentence. One tap closes it, or it fades after about 1.5 s.
- **A plain floor** (nothing to say): no pop-in, only a short banner "Floor 9"
  (about 0.8 s, nothing to tap).
- **Order**: the pop-in comes first; a shortcut, a parley or a store of the
  landing follows it (the event sheet is its own step).
- **Motion**: it opens in 120 ms and fades in 100 ms (the 400 ms rule). FAST:
  skipped (the floors go by). Reduce Motion: no fade, it stays until a tap or
  1.5 s. Shown once a floor, not again on a resume of the same landing.
- **One choice a screen**: it asks nothing; a tap only closes it.

## What the rows say (today's words)
- Ambush: `tower_ambush_tag` ("Ambush: foes strike first"), split in a title
  "Ambushed!" and "Foes strike first." (two keys instead of one).
- Weather: the tag's line ("Rain · Fire −30% · ...") and the sentence its tap
  reads today (`weather effectKey`).
- Boss / warden: `tower_floor_boss` / `_warden` and `tower_boss_line_N`.
- Heat: the curse list's name and line (`towerHeatCursesOf`).
- Hex, affixes: their labels (`tower_hex_tag`, `affixLabelKey`).

## What UX needs from Core
Today's tags give most of the words already, each in its own place. To keep
the pop-in and the tags from drifting apart, one function:
`towerFloorEffectsOf(run, data)` returning an ordered list of effects, each
with a kind (ambush, elite, weather, storm, hex, affix, heat, boss, warden), a
name key and a one-sentence key, and a red/neutral flag, empty on a plain
floor. The missing words (Narrative): an Elite sentence ("A tougher foe leads
this fight: more health, a bigger chest." is a draft), the ambush split.
