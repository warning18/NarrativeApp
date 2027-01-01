# Rules 39 switched on: what the PR changes

For the one PR that turns `towerPeopleSkillsLive` on (lib/data/tower/tower_tables.dart),
after UX-3's characters and signs. Measured on claude/core-people-rogue @64e9f5938.

## A new climb (and a new descent)

With the switch on, `towerRulesLive` is 39, so a climb or a descent begun
from then on plays rules 39 (`TowerRun.peopleSkills`):

- The starting die's sixth face, the people's technique, becomes the skill of
  the hero's people and calling: 25 skills, five per calling
  (people_core.dart `peopleSkillIds`). The face is never a card and never
  raised.
- Each people plays by its rule: the troll's sky (day and night, the rolls),
  the goblin's versions, the naga's swell, the human's word, the voidkin's debt.
  The goblin's count, the troll's sky and the voidkin's debt carry from fight
  to fight in the climb. The debt is repaid after each fight won: 3 for the
  warrior, cleric and mage, 1 for the ranger and rogue.
- The goblin rogue, the goblin, troll and voidkin cleric and the human mage
  keep their old technique known (off the die, never offered back).
- The orcs, dwarves and elves are called the Tower's Trolls, Goblins and
  Nagas (tower_people_name.dart).
- Win rates, 1,000 climbs a line, every unlock (wins per 100; today = rules 38):

| Calling | Troll | Goblin | Naga | Human | Voidkin |
|---|---|---|---|---|---|
| Warrior (today / 39) | — | — | 38.6 / 39.3 | 25.4 / 26.5 | 29.0 / 29.0 |
| Ranger | — | — | 29.7 / 30.8 | 38.0 / 37.1 | 33.6 / 36.6 |
| Rogue | — | — | 26.9 / 24.2 | 33.7 / 30.5 | 36.1 / 36.8 |
| Cleric (today / 39) | 16.7 / 18.3 | 23.9 / 25.8 | 21.2 / 20.2 | 25.2 / 22.5 | 16.7 / 16.7 |
| Mage | 25.1 / 22.4 | 31.2 / 30.4 | 19.6 / 23.1 | 24.4 / 24.3 | 23.0 / 22.3 |

  (The troll and goblin rows of the first three callings are in
  people-powers-study.md's earlier rounds.)
- New players (16,000 climbs, no unlocks, all callings): 4.51% with the whole
  set, against 4.63% on rules 38.
- Descent: warrior 43.1 → 45.95, ranger 42.25 → 45.8, rogue 31.25 → 29.6.
  The cleric's and the mage's, per people (1,000 descents a line, every
  unlock, rules 38 → 39; a first number, nothing retuned):

| Calling | Troll | Goblin | Naga | Human | Voidkin | Mean |
|---|---|---|---|---|---|---|
| Cleric | 24.5 → 21.6 | 32.1 → 30.3 | 29.0 → 31.1 | 36.0 → 28.1 | 27.1 → 30.3 | 29.7 → 28.3 |
| Mage | 45.3 → 40.8 | 46.4 → 44.4 | 48.6 → 54.6 | 50.0 → 50.3 | 44.9 → 43.3 | 47.0 → 46.7 |

  The two that move most: the cleric human −7.9 (−2.7 in the Tower) and the
  mage naga +6.0 (+3.5 in the Tower); then the mage troll −4.5 and the cleric
  troll −2.9.

## A saved climb

- A climb saved before keeps its own rules: `TowerRun.rules` and
  `peopleSkills` are read from the save, and an old save has no
  `peopleSkills`, so it plays rules 38 to its end. Its die, names and numbers
  do not change.
- The new saved fields (`peopleSkills`, `goblinUses`, `trollNight`,
  `voidkinDebt`) are written only when set, and read as off or 0 when absent.
- A descent asked on 38 stays 38; only one asked on 39 plays the peoples'
  skills.

## The pins and guards QA signs on

With the switch turned on locally (not pushed), these tests move. Each one
passes with the switch off.

| Test | What moves | Why |
|---|---|---|
| qa_tower_live_pin_test, no unlocks | floor20 156 → 179, floorSum 8527 → 8637, top 22 → 21 | the live Tower is rules 39 |
| qa_tower_live_pin_test, all unlocks | floor20 405 → 398, floorSum 12397 → 12469, top 126 → 143 | same |
| tower_rules39_test "the switch: off, live stays 38" | expects the switch off | the switch itself |
| tower_rules38_test, tower_rules37_test "live and the newest" | live 38 → 39 | the live rules |
| tower_levelup_loot_test "the app starts new climbs on the live rules" | 38 → 39 | the live rules |
| qa_lifted_card_says_all_test | the hound die's card no longer says "No Mana face" | the starting die's sixth face is now the people skill, so the die the card is compared with changed |
| qa_book_splash_said_test "a volley's page says what the other foes take" | no volley page found in its climbs | the live climbs it plays changed |

| tower_first_legate_test | floorSum 3477 → 3451, top 10 → 8, wall 8 | the new player's live climb |
| tower_careful_pin_test (the careful mage) | floorSum 58940 → 59291, top 584 → 574 | the live climb |
| tower_careful_cleric_cap_test | floorSum 59942 → 59842, top 617 → 565 | the live climb |
| descent_pin_test "a new descent: the gate" | mage (7, 399) → (8, 394), rogue (7, 397) → (6, 390), cleric (4, 325) → (3, 331), ranger (10, 400) → (9, 406); warrior (8, 391) the same | a new descent plays 39 |

(Found by QA; measured again on the branch after the fixes of QA's review,
the same figures.) The two descent pins "begun before" stay as they are:
their replays start without the peoples' skills
(`descentPeopleSkillsOverride = false`, as the other "begun before"
overrides).

- The live pins above, with the "live is 38" checks, are Core's to re-pin in
  the PR, with QA's sign-off on the
  two live curves.
- The last two are QA's guards: QA decides whether to pin them to rules 38
  (`rules: 38`) or to update what they look for. Core does not change them.
- Not run with the switch on: the rest of the suite (CI will). Every
  people_* test, tower_rules28 and tower_rules39, l10n_data,
  french_data_lint, spell_preview, the drawer and kindler tests, hero_payoff,
  armour_meter_preview, qa_tower_fight_read, qa_fight_page_stills,
  qa_tower_sim and qa_tower_sweep pass on the branch.
