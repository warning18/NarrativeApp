# Clans and oaths: what you gain, what you give up (draft)

Words for the clan temple and the oath page, from Core's rules
(`docs/simulation/tower-clan-offers.md`, `tower_clans.dart`, `tower_tables.dart`,
`clan-dice.md`). Plain words, no figure in the text, at most about 60
characters a line. EN and FR, « vous », « Estime » as the game says it.
Nothing is built.

## What the code says (the facts these lines rest on)

- Taking a clan's gift (a skill of a branch it sponsors) raises your standing with it by a step; its allies gain a smaller step; its rivals lose one.
- Allies: Dominion with Crows; Vigil with Compact and Penitents; Compact with Mire. Rivals: Dominion with Vigil, Mire and Penitents; Vigil with Crows; Compact with Penitents; Mire with Penitents.
- When a clan's standing is full, its oath is offered. The oath gives: the clan's die (kept for the oath alone), a free pass at its guardian's parley, half price at its merchant, the clan held at Friend in fights, and the clan's fourth skill.
- Each clan's die: Dominion the lantern die (Light strikes), Vigil the vigil die (Light, heals, a second chance), Compact the cinder die (Fire that breaks a guard), Mire the court die (Water, poison, a favour owed), Crows the tally die (many Water strikes), Penitents the ossuary die (Earth, burdens carried).

## The temple (one pair per clan)

Template, EN: "Its skills · standing up with: {allies}" / "Standing down with: {rivals}".
FR: « Ses compétences · estime en hausse\u00a0: {allies} » / « Estime en baisse\u00a0: {rivals} ».

| Clan | Gain (EN) | Gain (FR) | Cost (EN) | Cost (FR) |
|---|---|---|---|---|
| Lantern Dominion | Its skills · standing up with: Crows | Ses compétences · estime en hausse\u00a0: Corneilles | Standing down with: Vigil, Mire, Penitents | Estime en baisse\u00a0: Veille, Marais, Pénitents |
| Grey Vigil | Its skills · standing up with: Compact, Penitents | Ses compétences · estime en hausse\u00a0: Pacte, Pénitents | Standing down with: Dominion, Crows | Estime en baisse\u00a0: Domaine, Corneilles |
| Cinder Compact | Its skills · standing up with: Vigil, Mire | Ses compétences · estime en hausse\u00a0: Veille, Marais | Standing down with: Penitents | Estime en baisse\u00a0: Pénitents |
| Mire Courts | Its skills · standing up with: Compact | Ses compétences · estime en hausse\u00a0: Pacte | Standing down with: Dominion, Penitents | Estime en baisse\u00a0: Domaine, Pénitents |
| Salt Crows | Its skills · standing up with: Dominion | Ses compétences · estime en hausse\u00a0: Domaine | Standing down with: Vigil | Estime en baisse\u00a0: Veille |
| Ashen Penitents | Its skills · standing up with: Vigil | Ses compétences · estime en hausse\u00a0: Veille | Standing down with: Dominion, Compact, Mire | Estime en baisse\u00a0: Domaine, Pacte, Marais |

## The oath page (final: Core confirmed the facts, 2.10.455)

One list of short lines, the same for every clan; the die's name comes from the
existing `tower_oath_die` ("Their die: {die}"). Suggested keys `tower_oath_gain_*`.

Gain:

| Key | EN | FR |
|---|---|---|
| (existing) `tower_oath_die` | Their die: {die} | Leur dé : {die} |
| `tower_oath_gain_parley` | A free pass at its guardian’s parley. | Passage libre au pourparler de son gardien. |
| `tower_oath_gain_price` | Half price at its merchants. | Moitié prix chez ses marchands. |
| `tower_oath_gain_skill` | The clan’s fourth skill, on the paths it sponsors for you. | La quatrième compétence du clan, sur les voies qu’il parraine pour vous. |
| `tower_oath_gain_resonance` | Its die’s low faces are worth more while it is in play. | Les petites faces de son dé valent plus tant qu’il est en jeu. |

Cost (what you give up):

| Key | EN | FR |
|---|---|---|
| `tower_oath_cost_one` | Only one oath a climb: the other clans close theirs. | Un seul serment par ascension : les autres clans ferment le leur. |
| `tower_oath_cost_none` | Nothing else is asked. | Rien d’autre n’est demandé. |

Facts (Core, in the code): the oath costs no standing with any clan; "held at
Friend in fights" changes nothing about foes, so no line says anything about
foes; the resonance is while the main clan's die is in play; the fourth skill
is only on the paths the clan sponsors for that hero's race and calling; a
rank-4 oath sworn from the start gives the same and costs the same. Only
gifts move standing: +2 to the clan, +1 to each ally, −1 to each rival (−2 at
Ash). At Ash, the temple's "Standing down" is stronger; if wanted, a short
tag `tower_cost_ash`: "Harder at Ash." / « Plus rude avec Cendre. » (the game's
word for that Heat is to be matched).

## What each clan leans to (from Core's facts, main 2.10.456)

One more short line per clan on the temple, saying what its gifts are mostly
made of (its gear slots, whether its skill cards may be spells, its two stats).
Suggested key `tower_clan_leans_<clan>`. Core's pouch weights and the
resulting "Dominion gives mostly gear" are left out: only the kind of thing.

| Clan | EN | FR |
|---|---|---|
| Dominion | Weapons and spells; Strength, Intelligence. | Armes et sorts\u00a0; Force, Intelligence. |
| Vigil | Armour; Constitution, Perception. | Armures\u00a0; Constitution, Perception. |
| Compact | Gear for every slot; Strength, Constitution. | Équipement de toute pièce\u00a0; Force, Constitution. |
| Mire | Footwear; Dexterity, Wisdom. | Chaussures\u00a0; Dextérité, Sagesse. |
| Crows | Weapons and spells; Dexterity, Luck. | Armes et sorts\u00a0; Dextérité, Chance. |
| Penitents | Headgear and spells; Wisdom, Constitution. | Coiffes et sorts\u00a0; Sagesse, Constitution. |

(The Drawer reads "lines" in place of "spells": the same key with a `_mage`
variant if the board is shown to one.) The four clan dice with no Ink face are
the Dominion's, the Compact's, the Crows' and the Penitents'; the card line
`die_no_ink_face` already covers them. A clan's die can also turn up in its
packet from standing 5, if the hero does not own it.
