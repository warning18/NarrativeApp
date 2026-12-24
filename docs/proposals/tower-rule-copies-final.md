# Tower rule texts: before / after (for 2.10.446)

Checked against main 536cc5bea (442 Steady dice, 443 the Kindler's spells
feed the Watchfire, 444 celebrations: none changes these texts, 443 adds the
spell to the Watchfire). The Tower reads `<key>_tower`; the story keeps `<key>`
(no armour meter, the old Fury and Watchfire there). No tunable figure is in a
text beyond the 5 and ×2.5 the Fury text carries today.

| Key | Now (shared) | Tower, EN | Tower, FR |
|---|---|---|---|
| `fury_tip` | Each hit you land, and each blow that reaches you, adds 1. At 5 the next damaging face is a heavy blow ×2.5. | Each striking face adds 1 as it lands, rerolls too. So does a blow that gets through, once a turn. At 5 the next damaging face is a heavy blow ×2.5. | Chaque face qui frappe en ajoute 1 dès qu’elle tombe, relances comprises. Un coup reçu aussi, une fois par tour. À 5, la prochaine face offensive est un coup lourd ×2,5. |
| `block_tip` | Stops {n} damage of the next blow …; doubled against the announced blow; lasts until the party’s next roll. | Adds {n} to your armour meter. Blows drain the meter first; it carries over from round to round, up to its cap, and is gone when the fight ends. | Ajoute {n} à votre jauge d’armure. Les coups vident la jauge d’abord\u00a0; elle passe d’une manche à l’autre, jusqu’à son plafond, et disparaît à la fin du combat. |
| `face_tip_blocks` | Blocks {n} damage | Adds {n} armour | Ajoute {n} d’armure |
| `gloss_block` | Stops damage from the next blow …; doubled against a blow an enemy has announced. It lasts until the party’s next roll. | Fills the armour meter. Blows drain the meter first; it carries over from round to round, up to its cap, and is gone when the fight ends. | Remplit la jauge d’armure. Les coups la vident d’abord\u00a0; elle passe d’une manche à l’autre, jusqu’à son plafond, et disparaît à la fin du combat. |
| `gloss_defend` | Builds block: it stops damage from the next blow …, doubled against an announced blow. | Fills the armour meter by the face’s value. | Remplit la jauge d’armure de la valeur de la face. |
| `impact_block` | Blocks {n} damage of the next blow. | Adds {n} to the armour meter. | Ajoute {n} à la jauge d’armure. |
| `watchfire_tip` | Healing past full feeds a fire that takes blows first; what is left at the round’s turn burns the enemy for ×2. | Each face that heals or gives mana, and each spell you cast, adds 1 fire; healing past full adds more. The fire takes blows first, and what is left at the round’s end burns the enemy ×2. | Chaque face qui soigne ou donne du mana, et chaque sort lancé, ajoute 1 feu\u00a0; les soins au-delà du plein en ajoutent davantage. Le feu encaisse les coups d’abord, et ce qu’il en reste à la fin de la manche brûle l’ennemi ×2. |

Also reworded (Tower-only practice text, edited in place):
`practice_cleric_meter` EN "… A Mana face, one that heals or gives mana, or a
spell you cast, adds 1 fire as it lands, rerolls too. …" / FR « … Une face de
mana, une face qui soigne ou donne du mana, ou un sort lancé, ajoute 1 feu dès
qu’elle tombe, relances comprises. … ». The Kindler’s playstyle line
(« Soigne et lance des sorts\u00a0; un Feu de veille qui brûle en retour ») already
fits.

Test: `test/tower_rule_texts_test.dart` checks every key of `towerRuleKeys`
reads its Tower copy in a Tower fight and the shared text otherwise.
