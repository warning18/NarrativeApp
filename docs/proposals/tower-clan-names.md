# Tower: how the clans' names read (a proposal, no code)

User feedback from v2.10.207: "improve naming of clans style", and on a card, the card **type**
(Skill, Upgrade, Die…) instead of "Gift Dominion". Words only; UX does the look.

## What reads badly today

The Tower shows each clan by a **short form** taken from `factions.json`, and the short forms
are not one kind of word:

| Clan | Full name (EN / FR) | Short form shown (EN / FR) |
|---|---|---|
| Lantern Dominion | Le Dominion de la Lanterne | Dominion / Dominion |
| Grey Vigil | La Veille Grise | Vigil / Veille |
| Cinder Compact | Le Pacte des Cendres | Compact / Pacte |
| Mire Courts | Les Cours du Marais | Mire / Marais |
| Salt Crows | Les Corneilles de Sel | Crows / Corneilles |
| Ashen Penitents | Les Pénitents de Cendre | Penitents / Pénitents |

- The short form **drops the one word that gave each clan its colour** (Lantern, Grey, Cinder,
  Mire, Salt, Ashen). "Gift · Dominion" or "Gift · Mire" says nothing about who they are.
- It is also uneven: "Dominion" and "Compact" are abstract, "Crows" and "Penitents" are
  people, "Mire" is a place, and « Marais » alone is a swamp, not a court.
- The tag "Gift · {clan}" repeats on every card, so the clan is the *only* thing that
  changes, and the card's own type is missing.

## Proposal

**1. One pattern: the two-word name, everywhere the clan is the subject.** Each full name is
already "material + noun" (lantern, grey, cinder, mire, salt, ash). Use it in full on the
oath card's heading, the Clans page and the rank screens; keep a one-word form only in tight
spots (a ripple line like "Crows +2 · Dominion +1"), and there use the **noun after the
adjective**, as now.

| Clan | Full (EN) | Full (FR) | Tight (EN) | Tight (FR) |
|---|---|---|---|---|
| Lantern Dominion | The Lantern Dominion | Le Dominion | Dominion | Dominion |
| Grey Vigil | The Grey Vigil | La Veille grise | Vigil | Veille |
| Cinder Compact | The Cinder Compact | Le Pacte des cendres | Compact | Pacte |
| Mire Courts | The Mire Courts | Les Cours du marais | Mire | Marais |
| Salt Crows | The Salt Crows | Les Corneilles de sel | Crows | Corneilles |
| Ashen Penitents | The Ashen Penitents | Les Pénitents de cendre | Penitents | Pénitents |

(« Le Dominion de la Lanterne » is too long for a heading: « Le Dominion » is the full form in
the Tower, since there is no other Dominion. The French lower-case « grise », « cendres »,
« marais », « sel » follow French titles of this kind; `factions.json` keeps its capitals.)

**2. A motto under the name, in the clan's own voice** (one short line, so the six read as
six different people). These are the lines the greetings already speak:

| Clan | Motto (EN) | Devise (FR) |
|---|---|---|
| Dominion | One flame, one law | Une flamme, une loi |
| Vigil | We do not look away | Nous ne détournons pas le regard |
| Compact | Asked for, and why | Demandé, et pourquoi |
| Mire | Courtesy first | La courtoisie d’abord |
| Crows | Every door has a price | Chaque porte a son prix |
| Penitents | Carry what you must | Portez ce qu’il faut |

(« One flame, one law » is the Dominion's own motto in `factions.json`; the other five are mine.)

**3. Keep one colour and one emblem per clan** (UX: the banner already exists): the name is
the second clue, the banner the first.

## The card's type, instead of "Gift · Clan"

The tag becomes the **type of what the card gives**, with the clan on the banner and its short
name small beside it: e.g. **Skill** · Crows. The words, EN / FR:

| Type | EN | FR |
|---|---|---|
| a skill | Skill | Compétence |
| an upgrade of a skill or a die | Upgrade | Amélioration |
| a die | Die | Dé |
| a sign | Sign | Signe |
| an object | Object | Objet |
| a title | Title | Titre |
| a stat | Stat | Stat |

`Gift` is dropped from the tag; the clan's gift is still said in the card's text. Keys: reuse
`tower_kind_gift` for the old tag, new `tower_card_type_<skill|upgrade|die|sign|object|title|stat>`
(Core and UX decide the exact set from what a card can hold). I will word the keys when UX
sends the picture.

## For the user to decide

1. The two-word names in full on the clan screens (my pick), or the short forms everywhere.
2. The mottos under the name (my pick: yes, on the oath card and the Clans page only).
3. The tag: type word with the clan beside it (my pick), or type word alone.
