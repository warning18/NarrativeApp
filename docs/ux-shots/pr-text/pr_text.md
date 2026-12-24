## What changed
A new fight page for ordinary Tower and Descent fights, and a page for the three giants. **It ships ON** (`simpleFightPage` defaults to true); story fights and the first practice fight keep today's page.

- **Ordinary fights** (`fight_simple.dart`): the hero from behind, the foes facing us; one plate per foe (name, health, next blow, elite tag, affixes, HEAVY, weakness/resistance marks, Flees!/FROZEN); one die strip (gauge, die, Reroll/Confirm/Roll, the calling's arts, spells); a word under the die for the face and its effects, a tap gives the sum.
- **It says what today's page says**: the blow's loss on every foe it reaches (splash), "KO" where it surely fells (KO rule included); the hero's health, armour meter and forecast; what struck you (a line above the hero); a waiting Hex or Silence and the Tide as small tags after the turn word; the fight log as a line in the hero's sheet; the edit-mode win button; the first climb's weather and "?" waits for Vica.
- **Giants** (`fight_colossus.dart`, UX-3's version B): the Blank Judge, Caged Flame and Empty Hood centred; the same words and tags. Caged Flame / Empty Hood get their own icon, head (Art) and description (Narrative).
- **Ram**: the plate and the word count the whole meter; the health and armour after it are foretold; Ram with no armour is refused with its reason (Core, Core-2).
- Held health numbers, pace of the foes' turn, hints (aim, hurry), potion = two taps, Victory word.

## To test
- Tower and Descent fights with 1, 2 and 3 foes at 360x640 and 360x800, English and French, 1.3x text.
- A Cleave on two foes (loss on both plates, KO), a heavy blow, a wind-up, guard held, a fled foe, Ram (Carver, floor 16+), a Hex, Silence, the Tide (round 8+, the warning from round 5).
- Hero's sheet (marks + Fight log). The three giants. A first climb (floors 1-3). Edit mode (win button).
- Story fights and the practice fight look as before.

## Touches another session's area
- **Core**: `fight_enemy_turn.dart`, `fight_ground.dart`, `fight_foe_dice.dart`, `fight_rounds.dart` (events, held health, pace, Ram dud; display only), `lib/providers/combat_settings_provider.dart` (one-time hint flags), `lib/combat/` (strike parts, burn events, Ram preview and forecast, from Core and Core-2), `tower_floor_effects.dart`, `enemies.json` (giants).
- **UX-3**: `fight_page_parts.dart`, `fight_foe_places.dart`, `fight_colossus.dart` (merged with their giants' work).
- **Narrative**: new `simple_*` strings, `bastion_dud_ram`, the two giants' descriptions.
- **Art**: `foes_front/`, plates, `colossus/` layers, the two giants' icons and heads.
- **QA**: guards merged from `claude/qa-fight-page-pins`; ~35 tests of today's page pinned with `pinTodaysFightPage()` (QA unpinned nine).
- Shared: `spells_panel.dart`, `fury_meter.dart`, `combat_vfx.dart`, `fight_board_view.dart` (first die tap leaves the one-time face tip for today's page), `fight_tower_panels.dart` (hero's sheet).
- A look note: icons on the new pages follow the icon scale (12/16/32), the potion and antidote rings use 24.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019ETFw2Y7wpHSXWG5mmACty
