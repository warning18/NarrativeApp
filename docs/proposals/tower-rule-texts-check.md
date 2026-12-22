# Texts shown in the Tower that no longer match its rules (a list, no PR)

The manager's ask (22 December 2026): every string shown in the Tower that describes Block, armour, Fury, Edge, Aim, Fire or ink and no
longer matches the rules, with the key, today's text and the smallest correction in the original style, EN + FR. Checked on main
(v2.10.411) against `lib/combat/armour_meter.dart`, `carver_core.dart`, `kindler_core.dart`, `inker_core.dart`, `tracker_core.dart`,
`drawer_core.dart` and Core's `tower-mechanics-core.md`.

## What the code says about the story

- **Block / the armour meter:** on in the Tower since v2.10.260, **off in story fights** (`armourMeterStoryLive = false`, the user's choice of
  8 December). So the story still plays the old Block rule (it stops the next blow, lasts until the party's next roll, doubled against an
  announced blow), and **the story's text must not change**.
- **The cores of the callings:** the Inker's, the Kindler's and the Tracker's are **Tower only** (`...CoreFor(tower)`); the Carver's is Tower
  only unless `carverStoryOn`. The story's Fury and Watchfire keep the old rules (a hit you land and a blow you take each add 1; healing past full
  feeds the fire).
- So the strings below are **shared with the story**: the Tower needs its **own copy** of each (Core's hook, like the calling labels: for example a
  `<key>_tower` read in Tower fights), and the story's text stays as it is. The Drawer's ink is the exception (item 8): its Ash Well rule is gone in every fight.

## The list

| # | Key (where shown) | Today (EN / FR) | What is wrong in the Tower | Smallest correction, Tower copy (EN / FR) |
|---|---|---|---|---|
| 1 | `gloss_block` (the Block icon's pop-in) | Stops damage from the next blow that reaches this fighter, then is used up; doubled against a blow an enemy has announced. It lasts until the party’s next roll. / Arrête les dégâts du prochain coup qui atteint ce combattant, puis s’épuise ; doublé contre un coup annoncé par un ennemi. Il dure jusqu’au prochain lancer du groupe. | Block now fills the armour meter, which soaks every blow and lasts the fight. | Fills the armour meter, which stops damage from every blow that reaches this fighter, first. It carries from round to round, up to its cap, and ends with the fight. / S’ajoute à la jauge d’armure, qui arrête d’abord les dégâts de chaque coup qui atteint ce combattant. Elle passe d’un tour à l’autre, jusqu’à son plafond, et s’achève avec le combat. |
| 2 | `gloss_defend` (the Defend face's pop-in) | Builds block: it stops damage from the next blow that reaches this fighter, doubled against a blow an enemy has announced. / Construit un blocage : il arrête les dégâts du prochain coup qui atteint ce combattant, doublé contre un coup annoncé par un ennemi. | Same rule. | Builds block: it fills the armour meter, which stops damage from every blow that reaches this fighter. / Construit un blocage : il remplit la jauge d’armure, qui arrête les dégâts de chaque coup qui atteint ce combattant. |
| 3 | `block_tip` (the Block icon on a fighter) | Stops {n} damage of the next blow that reaches this fighter; that blow uses it up. It is doubled against the blow an enemy has announced on this fighter. It lasts until the party’s next roll. | Same rule; and {n} is no longer "the next blow's" share. | Adds {n} to the armour meter, which stops damage from every blow that reaches this fighter, first. It lasts until the fight ends. (to check: item A below) |
| 4 | `impact_block` (a blow's preview) | Blocks {n} damage of the next blow. / (FR in the file) | A preview of the old rule. | Armour meter: stops {n} damage of this blow. (to check: item A) |
| 5 | `face_tip_blocks` (a die face's tip) | Blocks {n} damage / Bloque {n} dégâts | A Defend face adds to the meter, not to "a block of n". | Adds {n} to the armour meter / Ajoute {n} à la jauge d’armure (to check: item A) |
| 6 | `fury_tip` (the Fury icon) | Each hit you land, and each blow that reaches you, adds 1. At 5 the next damaging face is a heavy blow ×2.5. / Chaque coup porté, et chaque coup reçu, en ajoute 1. À 5, la prochaine face offensive est un coup lourd ×2,5. | The Carver's Fury is carved by each striking face as it lands, rerolls too, and a rerolled face keeps its notch; the foes' blow feeds it once a turn at most, and not when the armour meter stops it whole. | Each striking face adds 1 as it lands, on a roll or a reroll, and a face you roll away keeps its notch. A blow that reaches you adds 1 too, once a turn, unless the armour meter stops it whole. At 5 the next damaging face is a heavy blow ×2.5. / Chaque face qui frappe en ajoute 1 dès qu’elle tombe, au lancer comme à la relance, et une face relancée garde son cran. Un coup qui vous atteint en ajoute 1 aussi, une fois par tour, sauf si la jauge d’armure l’arrête entièrement. À 5, la prochaine face offensive est un coup lourd ×2,5. (×2.5 to check: item B) |
| 7 | `watchfire_tip` (the Watchfire icon) | Healing past full feeds a fire that takes blows first; what is left at the round’s turn burns the enemy for ×2. / Les soins au-delà du plein nourrissent un feu qui encaisse les coups d’abord ; ce qu’il en reste à la fin de la manche brûle l’ennemi ×2. | The Kindler's fire is fed by every kindling face as it lands (a Mana face, a Heal face, a skill that heals or gives mana), even at full health, not only by healing past full. | A face that heals or gives mana adds 1 fire as it lands, even at full health. The fire takes blows first; what is left at the round’s end burns the enemy. / Une face qui soigne ou donne du mana ajoute 1 feu dès qu’elle tombe, même en pleine santé. Le feu encaisse les coups d’abord ; ce qu’il en reste à la fin de la manche brûle l’ennemi. (×2 to check: item C) |
| 8 | `ash_well_tip_mage` (the Drawer's ink bar, every fight; **mine, from v2.10.389**) | Starts each fight empty. Ink from the die comes ×2 and lines cost 1 less; what is left after a win heals you. / Vide au début de chaque combat. L’encre du dé vient ×2 et les traits coûtent 1 de moins ; ce qu’il reste après une victoire vous soigne. | For the Drawer the pour replaced the Ash Well's double and its discount (`drawer_core.dart`: the double and the −1 are gone). No Tower copy needed: **the Drawer's text is wrong in the story too**. | Starts each fight empty. What is left after a win heals you. / Vide au début de chaque combat. Ce qu’il reste après une victoire vous soigne. |

## What is already right

`fury_blood_price_tip`, `fury_art_brace_tip`, `fury_art_shoulder_in_tip`, `fury_art_ram_tip` (all say "the armour meter" and match the Bastion kit),
`fury_full_log`, `armour_meter_tip`, `armour_guard_tip` (a foe's guard), `aim_called_shot`, `aim_scatter_warn`, `watchfire_round_log`,
`starter_*_tip` (the starters match Core's list), `tower_basic_rank_text_defend`, `perk_ironHide_desc` (the Perception half-block is separate).
There is no Edge tip in the strings; the Inker's practice line is the only Edge text that was wrong (replaced separately).

## Questions for Core (I have not guessed)

- **A. The Block numbers in the Tower.** What do `{n}` and the face tip show: the block face's value, or its value times `armourMeterBlockScale`? Is the "doubled against a blow an enemy has announced" rule still played in the Tower with the meter (the manager's brief said "block counts double against it")? My corrections drop the doubling; say if it stays.
- **B. The Carver's heavy blow ×2.5** (and ×1.5 for the Tracker's Called Shot): still the Tower's numbers?
- **C. The Watchfire's "×2"**: the Kindler's heal burns the foe for its amount once (`kindlerHealBurnShare` 1.0); is "×2" still right for the round-end burn, or should the tip drop it?
- **D. Hook:** a Tower copy of items 1 to 7 (not 8), for example `<key>_tower` read while a Tower fight is open. The story's text stays as it is.
