# Fight effects: before and after

QA played 157 skills on the new Tower fight page and listed the effects that
read badly (`docs/qa/fight-page-playthroughs.md`, "The skills"). `sheet.png`
shows each fix, before and after. Look only: no rule or number changes.

| | Fault | Fix | Where |
|---|---|---|---|
| a | A number had no outline, sat on the face, and an effect could hide a digit | A dark outline; on the new pages it stands beside the head; numbers are drawn after every effect | `lib/widgets/combat_vfx.dart` |
| b | A blow's neighbours drew a round target | The skill's own effect, smaller, with its number | `fight_effects.dart` (`_splashFx`), one call in `fight_dice_rules.dart` |
| c | A face that only guards or prays drew a "miss" on the foe | Nothing on the foe when the face deals no damage by nature | `fight_effects.dart` |
| d | Venomous Ambush's serpent stood taller than its target, over plates and the dice strip | Drawn at half size, whoever plays it | `skill_vfx.dart`, `painted_fx.dart`, `combat_vfx/vfx_fx.dart` |
| e | Wrath of Dawn's numbers ran down into the hero's plate; "+0" on a foe at full health; Winter Hush drew on one foe | Numbers spread on either side of the head; no "+0"; the hush on every foe it stuns | `combat_vfx.dart`, `fight_effects.dart` |

How it was checked: QA's tool (`test/qa_fight_page_skills_test.dart`) on local
copies of `claude/ux-2-colossus` and `claude/qa-fight-page-pins` with this
branch merged in. The pictures are the tool's, at 360x800, not a phone's.

Limits:
- The new place of the numbers applies on the new page and the giants' page
  only. Today's panels keep their place (the figure's box there is not the
  drawn head); they do get the outline.
- A plate's place is not known to the effects (the pages register the sprite
  as the fighter's card), so the hero's number goes behind the hero, where
  both pages are clear.
- "+0" was not reproduced by the tool: no case heals a foe at full health.
