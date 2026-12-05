# Tower: the death screen's words (a proposal, no code)

User feedback: when the hero dies, a blood filter runs down the screen and uncovers "You died",
with one short funny line in italics under it about this death, then a Continue button to the
recap. This note has the heading and 39 lines (EN and FR), grouped so a line can be picked by
cause. Every line is under about 65 characters, dry, Tower-flavoured and free of figures.

## The heading

| Key | EN | FR |
|---|---|---|
| `tower_death_title` | You died | Vous avez péri |

« Vous avez péri » uses *avoir*, so the hero's gender never shows. (If Core would
rather have « Vous êtes mort·e », say so; this avoids the question.)

## How the French stays gender-free

No line is a participle that agrees with the hero (« vous a eu » would have to be « eue » for a
heroine): the death lines name the killer as the subject (« La Fosse a eu raison de vous ») or
use the impersonal. « Vous a demandé » (indirect object) is the only « vous a » left.

## The lines (picked by cause)

**Generic pool (any death; also the fallback)** (`tower_death_generic_<n>`)

| n | EN | FR |
|---|---|---|
| 1 | The stair won. It usually does. | L’escalier a gagné. Il gagne souvent. |
| 2 | You will be remembered. Briefly. By the stair. | On se souviendra de vous. Un peu. L’escalier, surtout. |
| 3 | That was a choice. Not a good one. | C’était un choix. Pas le bon. |
| 4 | Somewhere, a landing sighs with relief. | Quelque part, un palier soupire de soulagement. |
| 5 | Death, unimpressed, files you under « again ». | La mort, blasée, vous range sous « encore ». |
| 6 | You found the one thing the Tower always delivers. | Vous avez trouvé ce que la Tour livre toujours. |

**Foe kind: person** (`tower_death_person_<n>`)

| n | EN | FR |
|---|---|---|
| 1 | A person did this. On purpose. Rude. | Quelqu’un l’a fait. Exprès. Quelle grossièreté. |
| 2 | Outdone by someone who goes to work in a Tower. | Quelqu’un d’ici a eu raison de vous. Presque un collègue. |

**Foe kind: beast** (`tower_death_beast_<n>`)

| n | EN | FR |
|---|---|---|
| 1 | Eaten, to a fairly standard recipe. | Une recette plutôt classique, et vous en étiez l’ingrédient. |
| 2 | Bested by something with fewer opinions than you. | Une bête avec moins d’opinions que vous a eu le dernier mot. |

**Foe kind: undead** (`tower_death_undead_<n>`)

| n | EN | FR |
|---|---|---|
| 1 | The dead are patient. You were not. | Les morts sont patients. Vous, non. |
| 2 | Now you queue with the rest of the dead. | Voilà : vous faites la queue avec les morts. |

**Foe kind: construct** (`tower_death_construct_<n>`)

| n | EN | FR |
|---|---|---|
| 1 | Beaten by something that never lived. Insult added. | Ce qui n’a jamais vécu a eu raison de vous : l’injure en prime. |

**Foe kind: void** (`tower_death_void_<n>`)

| n | EN | FR |
|---|---|---|
| 1 | The Void took you, and did not even say thanks. | Le Néant a pris, sans même un merci. |

**Foe kind: angel** (`tower_death_angel_<n>`)

| n | EN | FR |
|---|---|---|
| 1 | Smitten, politely, from above. | Un châtiment poli, venu d’en haut. |

**Foe kind: demon (the Pit)** (`tower_death_demon_<n>`)

| n | EN | FR |
|---|---|---|
| 1 | Felled by the Pit. It will tell its friends. | La Fosse a eu raison de vous. Elle le dira à ses amis. |

**Foe kind: giant** (`tower_death_giant_<n>`)

| n | EN | FR |
|---|---|---|
| 1 | It was large. You were in the way. | Il était grand. Vous étiez sur son chemin. |

**Element: Fire** (`tower_death_fire_<n>`)

| n | EN | FR |
|---|---|---|
| 1 | Cooked, and not to anyone’s taste. | La cuisson était à point. Personne n’en voulait. |

**Element: Ice** (`tower_death_ice_<n>`)

| n | EN | FR |
|---|---|---|
| 1 | Chilled to a stop. The stair was cold anyway. | Le froid a eu le dernier mot, sur un escalier déjà glacial. |

**Element: Water** (`tower_death_water_<n>`)

| n | EN | FR |
|---|---|---|
| 1 | Drowning on a staircase: almost an achievement. | Se noyer dans un escalier : presque un exploit. |

**Element: Earth** (`tower_death_earth_<n>`)

| n | EN | FR |
|---|---|---|
| 1 | A stone. That was all it took. | Un caillou. C’est tout ce qu’il a fallu. |

**Element: Wind** (`tower_death_wind_<n>`)

| n | EN | FR |
|---|---|---|
| 1 | The wind struck you from the stair like a bad idea. | Le vent a rayé votre nom de l’escalier, comme une mauvaise idée. |

**Element: Light** (`tower_death_light_<n>`)

| n | EN | FR |
|---|---|---|
| 1 | Far too bright an end for the Tower. | Une fin bien trop lumineuse pour la Tour. |

**Element: Void** (`tower_death_voidel_<n>`)

| n | EN | FR |
|---|---|---|
| 1 | The Void is tidy: nothing left to sweep. | Le Néant est ordonné : il n’y a rien à balayer. |

**Element: Electricity** (`tower_death_electric_<n>`)

| n | EN | FR |
|---|---|---|
| 1 | A spark, a jump, and nothing. | Une étincelle, un sursaut, puis plus rien. |

**No element (a plain blow)** (`tower_death_physical_<n>`)

| n | EN | FR |
|---|---|---|
| 1 | Nothing exotic: a good old blow. | Rien d’exotique : un bon vieux coup. |

**Status: Poison** (`tower_death_poison_<n>`)

| n | EN | FR |
|---|---|---|
| 1 | The poison took its time. So did you, to notice. | Le poison a pris son temps. Vous aussi, pour comprendre. |

**Status: Hex** (`tower_death_hex_<n>`)

| n | EN | FR |
|---|---|---|
| 1 | A Hex did the rest, in no hurry. | Un mauvais sort a fait le reste, sans se presser. |

**Floor band: very early (the first few floors)** (`tower_death_early_<n>`)

| n | EN | FR |
|---|---|---|
| 1 | So low in the Tower the stair felt embarrassed for you. | Si bas dans la Tour que l’escalier a eu honte pour vous. |
| 2 | The Tower had barely started. So had you. | La Tour commençait à peine. Vous aussi. |
| 3 | A short climb, but a sincere one. | Une courte ascension, mais sincère. |

**Floor band: the middle** (`tower_death_mid_<n>`)

| n | EN | FR |
|---|---|---|
| 1 | Halfway to something. Not quite anything. | À mi-chemin de quelque chose. Pas tout à fait. |
| 2 | The Middle Halls keep their guests. | Les Salles du milieu gardent leurs hôtes. |

**Floor band: near the top** (`tower_death_top_<n>`)

| n | EN | FR |
|---|---|---|
| 1 | So close to the Crown you could smell the draught. | Si près de la Couronne qu’on en sentait le courant d’air. |
| 2 | The view up here is wonderful. For the stair. | De là-haut, la vue est superbe. Pour l’escalier. |

**Warden floor** (`tower_death_warden_<n>`)

| n | EN | FR |
|---|---|---|
| 1 | The warden did what wardens do. Professionally. | Le gardien a fait son métier. Proprement. |
| 2 | Wardens ask for a word. You offered a die. | Les gardiens demandent un mot. Vous avez offert un dé. |

**Boss floor** (`tower_death_boss_<n>`)

| n | EN | FR |
|---|---|---|
| 1 | What stood between you and the top had the last word. | Ce qui se tenait entre vous et le sommet a eu le dernier mot. |
| 2 | The Crown asked you to leave. Firmly. | La Couronne vous a demandé de partir. Fermement. |

Counts (for the picker): generic 6; person 2; beast 2; undead 2; construct 1; void 1; angel 1;
demon 1; giant 1; fire 1; ice 1; water 1; earth 1; wind 1; light 1; voidel (the Void element) 1;
electric 1; physical 1; poison 1; hex 1; early 3; mid 2; top 2; warden 2; boss 2. Keys are
`tower_death_<group>_<n>`, n from 1.

## The fields I need to pick a line (to ask Core)

1. **The killing blow's foe kind**: the `kind` of its enemy (`enemies.json`: person, beast,
   undead, construct, void, angel, demon, giant). If it is a poison or Hex tick with no foe
   behind it, there is none.
2. **The killing blow's element**: Fire, Ice, Water, Earth, Wind, Light, Void, Electricity, or
   none (a plain blow). Plus **whether the last damage was a poison or a Hex tick** (a status
   death, not a blow).
3. **The floor** (it gives the band: very early is the first few floors; the Lower Stairs,
   Middle Halls and Crown bands exist already as `tower_band_1` to `_3`) and whether it was a
   **warden or boss floor** (`TowerFloorKind`).
4. A **seed for the pick** (the run seed and floor, so a line is the same if the screen is
   rebuilt).

## A way to pick (Core decides)

Collect the groups that apply: the status (poison or hex) if any, the element, the foe kind, the
band, the warden or boss group if it is one, and always the generic group. Pick one group (seeded),
then one line in it. Making the warden and boss groups win on their floors (they are rarer and
more specific) and the early group win on the very first floors keeps the jokes about the
right death.

## Dart (not pasted; for Core or UX, checked with analyze and the three French tests)

```dart
  'tower_death_title': {
    AppLanguage.en:
        'You died',
    AppLanguage.fr:
        'Vous avez péri',
  },
  'tower_death_generic_1': {
    AppLanguage.en:
        'The stair won. It usually does.',
    AppLanguage.fr:
        'L’escalier a gagné. Il gagne souvent.',
  },
  'tower_death_generic_2': {
    AppLanguage.en:
        'You will be remembered. Briefly. By the stair.',
    AppLanguage.fr:
        'On se souviendra de vous. Un peu. L’escalier, surtout.',
  },
  'tower_death_generic_3': {
    AppLanguage.en:
        'That was a choice. Not a good one.',
    AppLanguage.fr:
        'C’était un choix. Pas le bon.',
  },
  'tower_death_generic_4': {
    AppLanguage.en:
        'Somewhere, a landing sighs with relief.',
    AppLanguage.fr:
        'Quelque part, un palier soupire de soulagement.',
  },
  'tower_death_generic_5': {
    AppLanguage.en:
        'Death, unimpressed, files you under « again ».',
    AppLanguage.fr:
        'La mort, blasée, vous range sous «\u00a0encore\u00a0».',
  },
  'tower_death_generic_6': {
    AppLanguage.en:
        'You found the one thing the Tower always delivers.',
    AppLanguage.fr:
        'Vous avez trouvé ce que la Tour livre toujours.',
  },
  'tower_death_person_1': {
    AppLanguage.en:
        'A person did this. On purpose. Rude.',
    AppLanguage.fr:
        'Quelqu’un l’a fait. Exprès. Quelle grossièreté.',
  },
  'tower_death_person_2': {
    AppLanguage.en:
        'Outdone by someone who goes to work in a Tower.',
    AppLanguage.fr:
        'Quelqu’un d’ici a eu raison de vous. Presque un collègue.',
  },
  'tower_death_beast_1': {
    AppLanguage.en:
        'Eaten, to a fairly standard recipe.',
    AppLanguage.fr:
        'Une recette plutôt classique, et vous en étiez l’ingrédient.',
  },
  'tower_death_beast_2': {
    AppLanguage.en:
        'Bested by something with fewer opinions than you.',
    AppLanguage.fr:
        'Une bête avec moins d’opinions que vous a eu le dernier mot.',
  },
  'tower_death_undead_1': {
    AppLanguage.en:
        'The dead are patient. You were not.',
    AppLanguage.fr:
        'Les morts sont patients. Vous, non.',
  },
  'tower_death_undead_2': {
    AppLanguage.en:
        'Now you queue with the rest of the dead.',
    AppLanguage.fr:
        'Voilà\u00a0: vous faites la queue avec les morts.',
  },
  'tower_death_construct_1': {
    AppLanguage.en:
        'Beaten by something that never lived. Insult added.',
    AppLanguage.fr:
        'Ce qui n’a jamais vécu a eu raison de vous\u00a0: l’injure en prime.',
  },
  'tower_death_void_1': {
    AppLanguage.en:
        'The Void took you, and did not even say thanks.',
    AppLanguage.fr:
        'Le Néant a pris, sans même un merci.',
  },
  'tower_death_angel_1': {
    AppLanguage.en:
        'Smitten, politely, from above.',
    AppLanguage.fr:
        'Un châtiment poli, venu d’en haut.',
  },
  'tower_death_demon_1': {
    AppLanguage.en:
        'Felled by the Pit. It will tell its friends.',
    AppLanguage.fr:
        'La Fosse a eu raison de vous. Elle le dira à ses amis.',
  },
  'tower_death_giant_1': {
    AppLanguage.en:
        'It was large. You were in the way.',
    AppLanguage.fr:
        'Il était grand. Vous étiez sur son chemin.',
  },
  'tower_death_fire_1': {
    AppLanguage.en:
        'Cooked, and not to anyone’s taste.',
    AppLanguage.fr:
        'La cuisson était à point. Personne n’en voulait.',
  },
  'tower_death_ice_1': {
    AppLanguage.en:
        'Chilled to a stop. The stair was cold anyway.',
    AppLanguage.fr:
        'Le froid a eu le dernier mot, sur un escalier déjà glacial.',
  },
  'tower_death_water_1': {
    AppLanguage.en:
        'Drowning on a staircase: almost an achievement.',
    AppLanguage.fr:
        'Se noyer dans un escalier\u00a0: presque un exploit.',
  },
  'tower_death_earth_1': {
    AppLanguage.en:
        'A stone. That was all it took.',
    AppLanguage.fr:
        'Un caillou. C’est tout ce qu’il a fallu.',
  },
  'tower_death_wind_1': {
    AppLanguage.en:
        'The wind struck you from the stair like a bad idea.',
    AppLanguage.fr:
        'Le vent a rayé votre nom de l’escalier, comme une mauvaise idée.',
  },
  'tower_death_light_1': {
    AppLanguage.en:
        'Far too bright an end for the Tower.',
    AppLanguage.fr:
        'Une fin bien trop lumineuse pour la Tour.',
  },
  'tower_death_voidel_1': {
    AppLanguage.en:
        'The Void is tidy: nothing left to sweep.',
    AppLanguage.fr:
        'Le Néant est ordonné\u00a0: il n’y a rien à balayer.',
  },
  'tower_death_electric_1': {
    AppLanguage.en:
        'A spark, a jump, and nothing.',
    AppLanguage.fr:
        'Une étincelle, un sursaut, puis plus rien.',
  },
  'tower_death_physical_1': {
    AppLanguage.en:
        'Nothing exotic: a good old blow.',
    AppLanguage.fr:
        'Rien d’exotique\u00a0: un bon vieux coup.',
  },
  'tower_death_poison_1': {
    AppLanguage.en:
        'The poison took its time. So did you, to notice.',
    AppLanguage.fr:
        'Le poison a pris son temps. Vous aussi, pour comprendre.',
  },
  'tower_death_hex_1': {
    AppLanguage.en:
        'A Hex did the rest, in no hurry.',
    AppLanguage.fr:
        'Un mauvais sort a fait le reste, sans se presser.',
  },
  'tower_death_early_1': {
    AppLanguage.en:
        'So low in the Tower the stair felt embarrassed for you.',
    AppLanguage.fr:
        'Si bas dans la Tour que l’escalier a eu honte pour vous.',
  },
  'tower_death_early_2': {
    AppLanguage.en:
        'The Tower had barely started. So had you.',
    AppLanguage.fr:
        'La Tour commençait à peine. Vous aussi.',
  },
  'tower_death_early_3': {
    AppLanguage.en:
        'A short climb, but a sincere one.',
    AppLanguage.fr:
        'Une courte ascension, mais sincère.',
  },
  'tower_death_mid_1': {
    AppLanguage.en:
        'Halfway to something. Not quite anything.',
    AppLanguage.fr:
        'À mi-chemin de quelque chose. Pas tout à fait.',
  },
  'tower_death_mid_2': {
    AppLanguage.en:
        'The Middle Halls keep their guests.',
    AppLanguage.fr:
        'Les Salles du milieu gardent leurs hôtes.',
  },
  'tower_death_top_1': {
    AppLanguage.en:
        'So close to the Crown you could smell the draught.',
    AppLanguage.fr:
        'Si près de la Couronne qu’on en sentait le courant d’air.',
  },
  'tower_death_top_2': {
    AppLanguage.en:
        'The view up here is wonderful. For the stair.',
    AppLanguage.fr:
        'De là-haut, la vue est superbe. Pour l’escalier.',
  },
  'tower_death_warden_1': {
    AppLanguage.en:
        'The warden did what wardens do. Professionally.',
    AppLanguage.fr:
        'Le gardien a fait son métier. Proprement.',
  },
  'tower_death_warden_2': {
    AppLanguage.en:
        'Wardens ask for a word. You offered a die.',
    AppLanguage.fr:
        'Les gardiens demandent un mot. Vous avez offert un dé.',
  },
  'tower_death_boss_1': {
    AppLanguage.en:
        'What stood between you and the top had the last word.',
    AppLanguage.fr:
        'Ce qui se tenait entre vous et le sommet a eu le dernier mot.',
  },
  'tower_death_boss_2': {
    AppLanguage.en:
        'The Crown asked you to leave. Firmly.',
    AppLanguage.fr:
        'La Couronne vous a demandé de partir. Fermement.',
  },
```
