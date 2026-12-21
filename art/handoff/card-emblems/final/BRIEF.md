# Tower card pictures, the final set (hand-off to UX-2, the user approved the emblems)

Five 96 x 64 8-bit palette PNGs, the cards' five ink colours, PixelLab (the two last changes are real PixelLab inpaints of the v3 pictures, so everything else is pixel for pixel). Each is a FULL picture like today's `assets/visuals/tower_cards/*.png` (cream ground and khaki shadow included), so it replaces the old file. `keyed/emblem_*.png` are the same pictures with the border-connected cream/khaki ground transparent, for when a card draws its own ground (the backgrounds are NOT part of this hand-off: the user has not chosen a set).
| File | Replaces (towerCardArt in lib/screens/tower/tower_card_art.dart) | What |
|---|---|---|
| `skill_book.png` | `skill:Fire`, `skill:Earth`, `skill:Wind`, `skill:Water`, `skill:Ice`, `skill:Light`, `skill:Electricity`, `skill:Void`, `skill:None` (all nine point to this one file) | the open technique book |
| `skill_rank_up.png` | a NEW key for the rank-up (skill upgrade) card | the same book with one clean red up-arrow (a shaft and one head) |
| `loot_equipment.png` | `gear` | a shaded classic anvil in profile with a sledge hammer floating above it, tilted |
| `spell_damage.png` | `spell:Damage` only (Ward, Heal and Hex keep theirs) | a khaki scroll with curled ends, red writing lines and small runes, no seal |
| `stat_point.png` | the Stat point card (`stat_point`) | the raised black fist on a red circle, plain cream ground |
Unchanged: `loot_item` (supplies/bundle), `loot_money` (purse), `die`, the gamble and rare pictures. Boards: `docs/art/boards/card-emblems-final.png` (today's and new on the ink and the colourful grounds), per step `card-emblems-v3.png` ... `-v5.png`.
Cost of this last step: 20 gens (two inpaints at 10 each). Whole emblem job (v1 to final) about 60 gens.

## The ground behind each card kind: the INK set (the user's choice, 21 Dec)
`grounds/card_bg_<skill|gear|potion|die|spell|purse>.png` (the same files as `art/handoff/card-backgrounds/ink/`), 96 x 64, 8-bit palette PNGs, PixelLab with the palette locked to the cards' cream, khaki, slate and black. Draw a card's keyed emblem (`keyed/emblem_*.png`) over its ground:
| Ground | Card kind | Emblem on it |
|---|---|---|
| `card_bg_skill` | skill (every element) AND the rank-up (the arrow now lives in the emblem) | `emblem_skill_book` / `emblem_skill_rank_up` |
| `card_bg_gear` | gear | `emblem_loot_equipment` |
| `card_bg_potion` | bundle (supplies) | today's flask picture (`loot_item`) |
| `card_bg_die` | die | today's dice picture (`die`) |
| `card_bg_spell` | spell | `emblem_spell_damage` for Damage; Ward, Heal, Hex keep theirs |
| `card_bg_purse` | purse | today's `loot_money` |
The code-stamped upgrade parchment is dropped. The stat point is a full picture (the fist on its own cream ground), no extra ground. Board: `docs/art/boards/card-backgrounds-ink.png` (each ground alone and under an emblem), `card-emblems-final.png`.
