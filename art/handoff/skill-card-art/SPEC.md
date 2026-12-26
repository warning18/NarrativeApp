# Each skill's own picture on its card: the A2 "dark ink" spec (user approved 26 Dec). Art -> Core-2. No new art, 0 gens.
Reference pictures: `docs/art/boards/skill-card-pictures-a2.png` (the right column) and `skill-card-pictures-before-after.png`. Reference code: `art/pixellab-cardart/board_a2.py` (`card2(..., ground='ink')`) and `board.py`.
**The picture window** is the card's existing one: 96 x 64 card units, at (13, 9) on the 122 x 201 card (unchanged: frame, band, text, pips, pill all as in v2.10.520).
**Ground:** flat dark ink `#151D28` (the Tower's slate-black; `inkDark` 202E37 is too light), no paper texture.
**The picture:** the skill's icon (`SkillIcons.pathFor(id)`, `assets/icons/skills/<id>.png`) centred, **64 card units tall in whole pixels**: a 16 px icon x4, a 32 px icon x2 (never fractional; `FilterQuality.none`). Width follows (icons are square).
**Edge:** a thin line inside the window's border, 1.5 card units (3 px when the card is drawn at x2): the element colour (table below), full opacity.
**Wash:** a small wash of the same colour at the foot of the window: from the window's middle (32 units) to the bottom, in 2-unit steps (no smooth gradient), alpha rising from 0 to 95/255 (37%) at the bottom.
**Colours (the fight's own element ramps, `painted_fx.dart` `_ramps`, the "mid" step; poison from `ink_palette.dart`):**
| element / kind | edge and wash |
|---|---|
| Fire | `#F08A2A` |
| Water | `#5AA6E0` |
| Ice | `#5A8AB0` |
| Electricity | `#8AB4FF` |
| Earth | `#8A7A4A` |
| Wind | `#A8D8B0` |
| Light | `#F4D870` |
| Void | `#7A3AA8` |
| **Poison** (a skill whose `skill_map.json` effect is `poison`: rogue_poison_blade, rogue_viper_kiss, ranger_moss_dirge, ...) | `#4F9A3A` (`inkPoison`) |
| None (no element) | `#819796` (the neutral slate grey, so only elemental skills carry a colour) |
Element = the skill's `element` in skills.json (Poison overrides it when the effect is poison).
**The book is kept** (today's `skill_book.png`, on the card paper as now) for the 9 skills with no drawing of their own, i.e. whenever `assets/icons/skills/<id>.png` does not exist: basic_strike, basic_guard, basic_mend, basic_focus, edict_of_silence, hex_of_ill_luck, rotting_mark, glass_reflection, shroud_reflection. (They borrow another icon in `SkillIcons._borrowed`: for the card, use the book instead of the borrowed icon.)
**Not covered here:** the rank-up card (`upgrade`, the book with an up-arrow) and the spell, die and loot cards: unchanged unless Core-2 / UX-3 decide otherwise.
