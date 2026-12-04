# Tower: calling mastery and clan rank (text)

Narrative's words for Core's design note `tower-mastery-clan-rank.md`
(`origin/claude/core`, 1c8441f0). A docs note; Core pastes the Dart blocks with
its PR (v2.10.155). No figure is written into any text: Core's numbers stay Core's.

Status: **Part 1, calling mastery, is ready (this file). Part 2, clan rank, follows
in the same file.**

---

# Part 1. Calling mastery

## What I wrote

- **25 rank titles** (5 callings × 5 ranks); rank 5 is the master's title.
- **5 sidegrade starting dice** (rank 2) and **5 sidegrade starting items** (rank 4),
  each with a name and one line, EN and FR.
- **One end-screen line** for a new rank: "{calling}: {title}".

## How they read

- Titles are **noun phrases that need no agreement** (« Main d’épée », « Lame de
  l’escalier », « Fantôme de l’escalier »), so the hero's gender never matters in
  French. The ladder runs from a deed to a place: a hand, a bearer, a blade of the
  stair, a wall of the landing; the master's title is the one that is *named for the
  Tower itself* ("The Unbroken", "Ghost of the Stair", "Light of the Stair").
- One title is a French joke worth keeping: the Rogue's rank 3, « Esprit d’escalier »
  (staircase wit: thinking of the retort when you are already on the way out), English
  "Staircase Wit".
- The dice and items are named from the Tower's own things (an edge, an inkwell, a
  censer, a waymark; a landing, ash, a stair, quiet hours). None repeats a die already
  in `dice.json` (`bulwark_die`, `lantern_die`, `gambler_die`...).
- Each line says what the object *feels like*, not what it does in numbers.

## Two assumptions for Core

1. **Tilt.** Each die line names a tilt (the Warrior's has fewer guards and more edge,
   the Mage's less ward and more spark, the Cleric's mending first). Core makes
   "same total face value, other faces"; if the faces come out otherwise, tell me the
   tilt and I reword the line. The same goes for the items, which I named as a
   **different shape** (an axe for the Warrior, a rod for the Mage, a knife, a mace, a
   bow); if a calling's starting item is not a weapon, the names change but not the
   keys.
2. **The slot.** I did not write a slot into any line.
### Rank titles

| Calling | 1 | 2 | 3 | 4 | 5 (the master) |
|---|---|---|---|---|---|
| Warrior / Guerrier | Sword-hand / Main d’épée | Shield-bearer / Porte-bouclier | Blade of the Stair / Lame de l’escalier | Wall of the Landing / Rempart du palier | The Unbroken / L’Inébranlable |
| Mage / Mage | Spark-bearer / Porte-étincelle | Voice of Ash / Voix de cendre | Flame-weaver / Tisse-flamme | Scribe of Embers / Scribe des braises | Keeper of the Last Flame / Garde de la dernière flamme |
| Rogue / Voleur | Light Fingers / Doigts légers | Shadow-step / Pas d’ombre | Staircase Wit / Esprit d’escalier | Knife in the Dark / Lame dans le noir | Ghost of the Stair / Fantôme de l’escalier |
| Cleric / Clerc | Lamp-bearer / Porte-lumignon | Hand of Mending / Main de guérison | Voice of the Quiet Hours / Voix des heures calmes | Refuge of the Faint / Refuge des faibles | Light of the Stair / Lumière de l’escalier |
| Ranger / Rôdeur | Eye of the Trail / Œil de la piste | Waymarker / Pose-jalons | Arrow of the Stair / Flèche de l’escalier | Long Sight / Longue-vue | Hawk of the Heights / Faucon des cimes |

### Sidegrade dice (rank 2)

| Calling | Name (EN / FR) | Line (EN) | Line (FR) |
|---|---|---|---|
| Warrior | Edge Die / Dé du tranchant | Fewer guards, more edge: the same weight, cut another way. | Moins de gardes, plus de tranchant : même poids, taillé autrement. |
| Mage | Inkwell Die / Dé de l’encrier | The apprentice’s die, dipped: less ward, more spark. | Le dé de l’apprenti, trempé : moins de garde, plus d’étincelle. |
| Rogue | Loaded Die / Dé pipé | It lands where you meant it to, more often than the table likes. | Il tombe où vous l’aviez voulu, plus souvent que la table ne l’aime. |
| Cleric | Censer Die / Dé de l’encensoir | Smoke before blows: mending first, strikes after. | La fumée avant les coups : guérir d’abord, frapper ensuite. |
| Ranger | Waymark Die / Dé du jalon | It marks the way: a steadier throw for a longer road. | Il marque le chemin : un jet plus sûr pour une route plus longue. |

### Sidegrade items (rank 4)

| Calling | Name (EN / FR) | Line (EN) | Line (FR) |
|---|---|---|---|
| Warrior | Landing Axe / Hache de palier | Heavy at the head, patient at the haft: made for a narrow stair. | Lourde en tête, patiente au manche : faite pour un escalier étroit. |
| Mage | Ash Rod / Verge de cendre | A burnt-out rod that still remembers a flame. | Une verge éteinte qui se souvient encore d’une flamme. |
| Rogue | Stair-Knife / Couteau d’escalier | Short, quiet, easy to lose and easy to find again. | Court, discret, facile à perdre et facile à retrouver. |
| Cleric | Mace of the Quiet Hours / Masse des heures calmes | It strikes softly, and keeps count. | Elle frappe doucement, et tient les comptes. |
| Ranger | Climber’s Bow / Arc du grimpeur | Light enough to carry all the way up. | Assez léger pour monter jusqu’en haut. |

### The end-screen line

| Key | EN | FR |
|---|---|---|
| `tower_mastery_rank_line` | {calling}: {title} | {calling} : {title} |

`{calling}` is the calling's name (`professionName`), `{title}` one of the 25
titles. Core may add "New rank" in front on the end screen; I would leave that to UX.

## Keys

`tower_mastery_title_<calling>_<n>` (n = 1 to 5), `tower_mastery_die_<calling>` and
`_line`, `tower_mastery_item_<calling>` and `_line`, `tower_mastery_rank_line`. The
callings are `warrior`, `mage`, `rogue`, `cleric`, `ranger`.

## Ready-to-paste block (mastery)

Pasted into `lib/l10n/app_strings.dart` and checked: `flutter analyze` clean; the French
lint, typography and address tests pass; then reverted.

```dart
  'tower_mastery_title_warrior_1': {
    AppLanguage.en:
        'Sword-hand',
    AppLanguage.fr:
        'Main d’épée',
  },
  'tower_mastery_title_warrior_2': {
    AppLanguage.en:
        'Shield-bearer',
    AppLanguage.fr:
        'Porte-bouclier',
  },
  'tower_mastery_title_warrior_3': {
    AppLanguage.en:
        'Blade of the Stair',
    AppLanguage.fr:
        'Lame de l’escalier',
  },
  'tower_mastery_title_warrior_4': {
    AppLanguage.en:
        'Wall of the Landing',
    AppLanguage.fr:
        'Rempart du palier',
  },
  'tower_mastery_title_warrior_5': {
    AppLanguage.en:
        'The Unbroken',
    AppLanguage.fr:
        'L’Inébranlable',
  },
  'tower_mastery_title_mage_1': {
    AppLanguage.en:
        'Spark-bearer',
    AppLanguage.fr:
        'Porte-étincelle',
  },
  'tower_mastery_title_mage_2': {
    AppLanguage.en:
        'Voice of Ash',
    AppLanguage.fr:
        'Voix de cendre',
  },
  'tower_mastery_title_mage_3': {
    AppLanguage.en:
        'Flame-weaver',
    AppLanguage.fr:
        'Tisse-flamme',
  },
  'tower_mastery_title_mage_4': {
    AppLanguage.en:
        'Scribe of Embers',
    AppLanguage.fr:
        'Scribe des braises',
  },
  'tower_mastery_title_mage_5': {
    AppLanguage.en:
        'Keeper of the Last Flame',
    AppLanguage.fr:
        'Garde de la dernière flamme',
  },
  'tower_mastery_title_rogue_1': {
    AppLanguage.en:
        'Light Fingers',
    AppLanguage.fr:
        'Doigts légers',
  },
  'tower_mastery_title_rogue_2': {
    AppLanguage.en:
        'Shadow-step',
    AppLanguage.fr:
        'Pas d’ombre',
  },
  'tower_mastery_title_rogue_3': {
    AppLanguage.en:
        'Staircase Wit',
    AppLanguage.fr:
        'Esprit d’escalier',
  },
  'tower_mastery_title_rogue_4': {
    AppLanguage.en:
        'Knife in the Dark',
    AppLanguage.fr:
        'Lame dans le noir',
  },
  'tower_mastery_title_rogue_5': {
    AppLanguage.en:
        'Ghost of the Stair',
    AppLanguage.fr:
        'Fantôme de l’escalier',
  },
  'tower_mastery_title_cleric_1': {
    AppLanguage.en:
        'Lamp-bearer',
    AppLanguage.fr:
        'Porte-lumignon',
  },
  'tower_mastery_title_cleric_2': {
    AppLanguage.en:
        'Hand of Mending',
    AppLanguage.fr:
        'Main de guérison',
  },
  'tower_mastery_title_cleric_3': {
    AppLanguage.en:
        'Voice of the Quiet Hours',
    AppLanguage.fr:
        'Voix des heures calmes',
  },
  'tower_mastery_title_cleric_4': {
    AppLanguage.en:
        'Refuge of the Faint',
    AppLanguage.fr:
        'Refuge des faibles',
  },
  'tower_mastery_title_cleric_5': {
    AppLanguage.en:
        'Light of the Stair',
    AppLanguage.fr:
        'Lumière de l’escalier',
  },
  'tower_mastery_title_ranger_1': {
    AppLanguage.en:
        'Eye of the Trail',
    AppLanguage.fr:
        'Œil de la piste',
  },
  'tower_mastery_title_ranger_2': {
    AppLanguage.en:
        'Waymarker',
    AppLanguage.fr:
        'Pose-jalons',
  },
  'tower_mastery_title_ranger_3': {
    AppLanguage.en:
        'Arrow of the Stair',
    AppLanguage.fr:
        'Flèche de l’escalier',
  },
  'tower_mastery_title_ranger_4': {
    AppLanguage.en:
        'Long Sight',
    AppLanguage.fr:
        'Longue-vue',
  },
  'tower_mastery_title_ranger_5': {
    AppLanguage.en:
        'Hawk of the Heights',
    AppLanguage.fr:
        'Faucon des cimes',
  },
  'tower_mastery_die_warrior': {
    AppLanguage.en:
        'Edge Die',
    AppLanguage.fr:
        'Dé du tranchant',
  },
  'tower_mastery_die_warrior_line': {
    AppLanguage.en:
        'Fewer guards, more edge: the same weight, cut another way.',
    AppLanguage.fr:
        'Moins de gardes, plus de tranchant\u00a0: même poids, taillé autrement.',
  },
  'tower_mastery_die_mage': {
    AppLanguage.en:
        'Inkwell Die',
    AppLanguage.fr:
        'Dé de l’encrier',
  },
  'tower_mastery_die_mage_line': {
    AppLanguage.en:
        'The apprentice’s die, dipped: less ward, more spark.',
    AppLanguage.fr:
        'Le dé de l’apprenti, trempé\u00a0: moins de garde, plus d’étincelle.',
  },
  'tower_mastery_die_rogue': {
    AppLanguage.en:
        'Loaded Die',
    AppLanguage.fr:
        'Dé pipé',
  },
  'tower_mastery_die_rogue_line': {
    AppLanguage.en:
        'It lands where you meant it to, more often than the table likes.',
    AppLanguage.fr:
        'Il tombe où vous l’aviez voulu, plus souvent que la table ne l’aime.',
  },
  'tower_mastery_die_cleric': {
    AppLanguage.en:
        'Censer Die',
    AppLanguage.fr:
        'Dé de l’encensoir',
  },
  'tower_mastery_die_cleric_line': {
    AppLanguage.en:
        'Smoke before blows: mending first, strikes after.',
    AppLanguage.fr:
        'La fumée avant les coups\u00a0: guérir d’abord, frapper ensuite.',
  },
  'tower_mastery_die_ranger': {
    AppLanguage.en:
        'Waymark Die',
    AppLanguage.fr:
        'Dé du jalon',
  },
  'tower_mastery_die_ranger_line': {
    AppLanguage.en:
        'It marks the way: a steadier throw for a longer road.',
    AppLanguage.fr:
        'Il marque le chemin\u00a0: un jet plus sûr pour une route plus longue.',
  },
  'tower_mastery_item_warrior': {
    AppLanguage.en:
        'Landing Axe',
    AppLanguage.fr:
        'Hache de palier',
  },
  'tower_mastery_item_warrior_line': {
    AppLanguage.en:
        'Heavy at the head, patient at the haft: made for a narrow stair.',
    AppLanguage.fr:
        'Lourde en tête, patiente au manche\u00a0: faite pour un escalier étroit.',
  },
  'tower_mastery_item_mage': {
    AppLanguage.en:
        'Ash Rod',
    AppLanguage.fr:
        'Verge de cendre',
  },
  'tower_mastery_item_mage_line': {
    AppLanguage.en:
        'A burnt-out rod that still remembers a flame.',
    AppLanguage.fr:
        'Une verge éteinte qui se souvient encore d’une flamme.',
  },
  'tower_mastery_item_rogue': {
    AppLanguage.en:
        'Stair-Knife',
    AppLanguage.fr:
        'Couteau d’escalier',
  },
  'tower_mastery_item_rogue_line': {
    AppLanguage.en:
        'Short, quiet, easy to lose and easy to find again.',
    AppLanguage.fr:
        'Court, discret, facile à perdre et facile à retrouver.',
  },
  'tower_mastery_item_cleric': {
    AppLanguage.en:
        'Mace of the Quiet Hours',
    AppLanguage.fr:
        'Masse des heures calmes',
  },
  'tower_mastery_item_cleric_line': {
    AppLanguage.en:
        'It strikes softly, and keeps count.',
    AppLanguage.fr:
        'Elle frappe doucement, et tient les comptes.',
  },
  'tower_mastery_item_ranger': {
    AppLanguage.en:
        'Climber’s Bow',
    AppLanguage.fr:
        'Arc du grimpeur',
  },
  'tower_mastery_item_ranger_line': {
    AppLanguage.en:
        'Light enough to carry all the way up.',
    AppLanguage.fr:
        'Assez léger pour monter jusqu’en haut.',
  },
  'tower_mastery_rank_line': {
    AppLanguage.en:
        '{calling}: {title}',
    AppLanguage.fr:
        '{calling}\u00a0: {title}',
  },
```

---

# Part 2. Clan rank

*(to follow in this file: the five shared rank names, the six clan titles, the greeting
lines of ranks 1, 3 and 5, the parley's +1 line and the Bargain's lower cost.)*
