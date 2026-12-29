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

## The oath page (the same gain line for all, the die named)

Gain, EN: "Its die ({die}), a free parley, half-price stalls, its fourth skill."
Gain, FR: « Son dé ({die}), un pourparler offert, des étals à moitié prix, sa quatrième compétence. »
(About 70 characters: the temple's "{die}" slot can drop the parenthesis on a small screen.)

Cost (draft, to confirm with Core below), EN: "Its rivals ({rivals}) cool toward you."
FR: « Ses rivaux ({rivals}) vous estiment moins. »

## What I could not determine, for Core

1. **What the oath itself costs.** The offers doc says a *gift* lowers its rivals' standing; it does not say the oath does. The "Cost" line above assumes the oath keeps those rivals cool, as the gift did. If the oath costs nothing, the line should say "Nothing is asked in return" rather than invent a cost.
2. **"Held at Friend in fights" (`towerPoliticsOf`)**: what it does to the foes of the sworn clan and of its rivals (do they spare, or hit harder?). I left it out of the lines because I do not know.
3. **"The main clan's die resonating"**: what it gives the hero (the sim doc says +1 on faces of 1 to 3). Left out; tell me if it should be said.
4. **One oath or several?** The offers doc says several oaths are allowed (the first is the main); the Tower strings say "One oath a climb." (`tower_one_oath`) and the temple UI drew one. I need the real rule before the oath page says it.
5. **The clan's fourth skill**: whether swearing opens it for every calling or only on branches the clan sponsors for that hero.
6. **Rank 4, "sworn from the start"**: whether the start-sworn oath gives the same as a sworn oath on the way (die, parley, half price), and the same cost.
7. **Heat (Ash)**: `towerRivalStandingOf(heat)` makes the rival drop bigger at the highest Heat: whether the temple's "Standing down" should say "more" there.
