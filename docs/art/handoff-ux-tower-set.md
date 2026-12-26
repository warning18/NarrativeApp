# Hand-off to UX: Tower art set, part 2 (approved by the user, 30 Nov 2026)

Board: `docs/art/boards/tower-set.png`. Files: `art/pixellab-tower-set/handoff/`. Art changes no code, number or layout; wiring is UX's. Catalogue: `art/pixellab-tower-set/jobs.json` and `gen.py` (prompts, seeds), 19 gens.

## 1. Foe icons (6), 32x32, transparent, dark recipe
`handoff/foe_icons/<id>.png` -> `assets/icons/enemies/<id>.png`
claimant_morrow, wreck_scavenger, knell_keeper, purifier_vell, glass_shepherd, brine_jack.
Then remove these six from `EnemyIcons._borrowed` (`lib/utils/pixel_icons/enemy_icons.dart`), so they stop showing the borrowed face (claimant_morrow = inquisition_high_warden, wreck_scavenger = street bandit, brine_jack = smuggler captain, knell_keeper = zealot, purifier_vell = inquisition warden, glass_shepherd = hollow reflection).

## 2. Pictorial glyphs (8), Apollo palette, transparent
`handoff/glyphs/<name>_24.png` (tags, 24 px) and `<name>_32.png` (spare, 32 px); names: setback, shortcut, rival, merchant, bargain, parley, boon, heat.
They replace the stock Material icons on the Tower event and UI tags:
- setback = `trending_down`, shortcut = `stairs`, rival = `bolt`, merchant = `storefront_outlined`, bargain = `balance`, parley = `verified_outlined`, boon = `auto_awesome`, heat = `local_fire_department`.
Suggested target: `assets/icons/tower/<name>_24.png` (your call). Draw them unscaled (24 px, nearest neighbour). `boon` and `heat` also work as the "Heat" and reward tags.
Look: thick near-black outline, flat Apollo colours, one spot colour each (setback red, shortcut orange, rival red, merchant gold, bargain teal, parley blue, boon gold, heat orange). They match the stat symbols and the bookmarks.

## 3. Event pictures (3), 96x64, cut paper (the tarot vignette look)
`handoff/events/event_{rival,setback,shortcut}.png` -> suggest `assets/visuals/tower_cards/event_<name>.png`
Today the rival duel, setback and shortcut tags have a stock icon only (no plate; `towerEventPlate` has parley, merchant and bargain only). Show each in the card art slot like the other vignettes (five tones + red, no text). `event_shortcut_v1.png` (with plants) is kept in `final/`, not for use.

## 4. Five glyphs for you to draw in code (24 px, Apollo colours)
Reference files in `handoff/glyphs_code/`: timer24 (`timer_outlined`), history24 (`history`), leave24 (`logout`), warning24 (`warning_amber`), dice_fallback24 (`casino`: the bookmark die, `art/pixellab-bookmarks/handoff/die_24.png`). They are drawn in code by `art/pixellab-tower-set/code_glyphs.py`: bold near-black outline, one flat Apollo spot colour, no shading. Reproduce the look in a painter, or just load these PNGs.

## Not included
No new NPCs, no brine_jack or tear_spawn figure (not approved).
