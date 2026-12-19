# The four other callings take their craft names (old → new, a table for the user to read)

The user's answer (19 December 2026): rename the other four callings the way the Mage became the
Drawer, **table first**. This is that table. Text only: the ids stay (`warrior`, `rogue`, `cleric`,
`ranger`), so saves, numbers, rules and the `_mage`-style keys are unchanged. No string changes until
the user has read this and said yes; the version comes from the manager.

## 1. The names

The craft names are the ones the user approved in `professions-crafts-names.md`: power is drawn through a
craft, and each calling's craft is the one its people already practise in the story (the dwarves cut, the
orcs ink, the humans keep the lamp, the elves read the trail).

| Id | Today (EN / FR) | New (EN / FR) | The craft | Why this word |
|---|---|---|---|---|
| `warrior` | Warrior / Guerrier | **Carver** / **Graveur** | cutting a mark deep, in blade, shield and stone | the dwarves' craft and the Quarrymen's; Fury is "carved" in the fight already |
| `rogue` | Rogue / Voleur | **Inker** / **Encreur** | ash-ink worked under the skin | the orcs' craft; Edge is the ink in the scar |
| `cleric` | Cleric / Clerc | **Kindler** / **Attiseur** | keeping a fire lit | the Watchfire is the Kindler's meter; « Attiseur » stirs and feeds a fire |
| `ranger` | Ranger / Rôdeur | **Tracker** / **Pisteur** | reading and following a trail | the elves' craft; the Trail is the Tracker's own bar |

French notes: the five French names are masculine nouns, as Guerrier, Voleur, Clerc and Rôdeur are today;
no gendered participle depends on the hero. « Allumeur » was the other choice for the Kindler; it is left
out because its feminine has a vulgar sense, and « Veilleur » reads as a watchman, not a fire.

## 2. Each class's line (`professions.json`, the hero-creation and the sheets)

| Id | Today (EN / FR) | New (EN / FR) |
|---|---|---|
| `warrior` | Front-line fighters who trade finesse for raw durability. / Des combattants de première ligne qui troquent la finesse contre une robustesse brute. | Front-line fighters who cut their strength into steel and trade finesse for raw durability. / Des combattants de première ligne qui gravent leur force dans l’acier et troquent la finesse contre une robustesse brute. |
| `rogue` | Fast, opportunistic, and always first to spot a good deal. / Rapides, opportunistes, et toujours les premiers à flairer une bonne affaire. | Fast, opportunistic, always first to spot a good deal, with the ink kept under the scar. / Rapides, opportunistes, toujours les premiers à flairer une bonne affaire, l’encre gardée sous la cicatrice. |
| `cleric` | Battlefield healers who temper their blows with restraint. / Des guérisseurs du champ de bataille qui tempèrent leurs coups par la retenue. | Battlefield healers who keep a fire lit and temper their blows with restraint. / Des guérisseurs du champ de bataille qui gardent un feu allumé et tempèrent leurs coups par la retenue. |
| `ranger` | Well-travelled scouts, equally at home with blade or bow. / Des éclaireurs qui ont beaucoup voyagé, aussi à l’aise avec la lame qu’avec l’arc. | Well-travelled scouts who follow a trail as well with a blade as with a bow. / Des éclaireurs qui ont beaucoup voyagé et suivent une piste aussi bien à la lame qu’à l’arc. |

The tag (Bulwark, Striker, Support, Skirmisher) and the play style line are unchanged: they describe the
rules, not the craft.

## 3. The other places the player reads the old names

Everything else that says "warrior", "rogue", "cleric", "ranger", "clerc", "voleur" or "rôdeur" in the data
(about 100 hits in the story file and the data) is a **plain word** (a clerk of the Registry, a thief, a
wandering ranger of the Void, a rogue wave, "se ranger"): it stays. Only these are the class:

| Where | Today | New |
|---|---|---|
| `app_strings.dart` `tower_unlock_cleric` | Begin as a Cleric. / Commencer en Clerc. | Begin as a Kindler. / Commencer en Attiseur. |
| `app_strings.dart` `tower_unlock_ranger` | Begin as a Ranger. / Commencer en Rôdeur. | Begin as a Tracker. / Commencer en Pisteur. |
| `skills.json` `bastion_of_stone` description | …the warrior’s iron stance… / …la posture de fer du guerrier… | …the Carver’s iron stance… / …la posture de fer du Graveur… |
| `skills.json` `stalker_ambush` French name | Embuscade du rôdeur | Embuscade du Pisteur |
| `professions.json` name, name_fr and description (§1, §2) | | |

Not renamed: the warhorn skill **Hurlement guerrier** (a war-cry, not the class), the Void's *Rôdeur du
Néant* (a monster), and the clerks and thieves of the story.

## 4. Tests that pin the old words

`qa_chapter1_playthrough_test` ("Human · Warrior"), plus the calling tiles, which read the name from the data
(`ux_tower_calling_tiles_test` "Choose the …"); I update them without weakening what they check, and list them in
the PR. Names in test titles and comments are left.

## 5. The next table

After the class names are settled, one table per calling for its own words (meter, starters, skills, spells),
Carver first, as the user asked ("table first, one calling at a time"). The Drawer's is done.
