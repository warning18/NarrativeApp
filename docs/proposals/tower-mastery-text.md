# Tower: calling mastery and clan rank (text)

Narrative's words for Core's design note `tower-mastery-clan-rank.md`
(`origin/claude/core`, 1c8441f0). A docs note; Core pastes the Dart blocks with
its PR (v2.10.155). No figure is written into any text: Core's numbers stay Core's.

Status: **Part 1, calling mastery, is ready (this file). Part 2, clan rank, is also ready below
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

Keys: `tower_clan_rank_<1-5>`, `tower_clan_title_<clan>` (rank 5), `tower_greet_<clan>_<merchant|guardian|bargain>_<1|3|5>`, `tower_clan_parley_edge` (slot `{n}`), `tower_clan_bargain_edge`, `tower_clan_rank_line` (slots `{clan}`, `{rank}`). The Vigil has no Bargain character, so it has six greetings. Rank names are nouns so they never agree with the hero's gender. No figure is written in any line.

### Shared rank names

| Rank | EN | FR |
|---|---|---|
| 1 | Known Face | Visage connu |
| 2 | Trusted Hand | Main sûre |
| 3 | Friend | Proche |
| 4 | Kin | Des nôtres |
| 5 | Honoured Guest | Hôte d’honneur |

### Titles at rank 5

| Clan | EN | FR |
|---|---|---|
| Lantern Dominion | Hand of the Lantern | Main de la Lanterne |
| Grey Vigil | Open Eye | Œil ouvert |
| Cinder Compact | Asked-For Blade | Lame demandée |
| Mire Courts | Guest of the Fen | Hôte du marais |
| Salt Crows | Keyholder | Porte-clefs |
| Ashen Penitents | Bearer of Ash | Porte-cendre |

### Greetings: Lantern Dominion

| Speaker | Rank | EN | FR |
|---|---|---|---|
| its merchant | 1 | The Lamp knows your face. Browse; the law is the same for all. | La Lanterne connaît votre visage. Regardez : la loi est la même pour tous. |
| its merchant | 3 | The Lamp counts you among its own. I keep the clean cloth for you. | La Lanterne vous compte parmi les siens. Je garde le linge propre pour vous. |
| its merchant | 5 | The Lantern’s honoured guest. Take what you need; the Ledger will understand. | L’hôte d’honneur de la Lanterne. Prenez ce qu’il vous faut ; le Registre comprendra. |
| its guardian | 1 | I know you. Speak, and keep it short. | Je vous connais. Parlez, et faites court. |
| its guardian | 3 | You carry the Lamp’s good word. Say what brings you. | Vous portez la bonne parole de la Lanterne. Dites ce qui vous amène. |
| its guardian | 5 | Pass, honoured guest. The stair is yours, and the Writ with it. | Passez, hôte d’honneur. L’escalier est à vous, et le Mandat avec. |
| the Tally-Clerk | 1 | Your page is in the ledger. It is a short one. | Votre page est dans le registre. Elle est courte. |
| the Tally-Clerk | 3 | Your page grows. I rule the lines gently for you. | Votre page s’allonge. Je tire les lignes avec douceur. |
| the Tally-Clerk | 5 | Yours is the page I keep open. I enter nothing without asking. | Votre page est celle que je garde ouverte. Je n’y inscris rien sans demander. |

### Greetings: Grey Vigil

| Speaker | Rank | EN | FR |
|---|---|---|---|
| its merchant | 1 | The Watch saw you pass. Take your time; we are awake. | La Veille vous a vu passer. Prenez votre temps ; nous sommes éveillés. |
| its merchant | 3 | Friends of the Watch pay what they can. Rest your eyes here. | Les proches de la Veille paient ce qu’ils peuvent. Reposez vos yeux ici. |
| its merchant | 5 | The Watch’s honoured guest. Nothing here is counted against you. | L’hôte d’honneur de la Veille. Rien ici n’est compté contre vous. |
| its guardian | 1 | We do not look away. State your business. | Nous ne détournons pas le regard. Dites ce qui vous amène. |
| its guardian | 3 | The Watch has your measure. Speak freely. | La Veille a pris votre mesure. Parlez librement. |
| its guardian | 5 | Pass. The long watch is yours as much as ours. | Passez. La longue veille est la vôtre autant que la nôtre. |

### Greetings: Cinder Compact

| Speaker | Rank | EN | FR |
|---|---|---|---|
| its merchant | 1 | A blade is asked for here, not sold. What do you ask? | On demande une lame ici, on ne l’achète pas. Que demandez-vous ? |
| its merchant | 3 | We know your hands. Ask, and ask again. | Nous connaissons vos mains. Demandez, et demandez encore. |
| its merchant | 5 | The Compact has asked your name. Take what you ask; no one will ask why. | Le Pacte a demandé votre nom. Prenez ce que vous demandez ; personne ne demandera pourquoi. |
| its guardian | 1 | Why should I let you by? | Pourquoi vous laisserais-je passer ? |
| its guardian | 3 | You have asked well. Ask me again; I will answer. | Vous avez bien demandé. Demandez-moi encore ; je répondrai. |
| its guardian | 5 | No one asks why you pass. Go on. | Personne ne demande pourquoi vous passez. Allez. |
| the Deaf Smith | 1 | He signs: I know your hand. | Il signe : je connais votre main. |
| the Deaf Smith | 3 | He signs: your hand is steady. Ask what you will. | Il signe : votre main est sûre. Demandez ce que vous voulez. |
| the Deaf Smith | 5 | He signs a word for you, and it is the word for anvil. | Il signe un mot pour vous, et c’est celui de l’enclume. |

### Greetings: Mire Courts

| Speaker | Rank | EN | FR |
|---|---|---|---|
| its merchant | 1 | The fen remembers a visitor. Sit; I will pour. | Le marais se souvient des visiteurs. Asseyez-vous ; je vous sers. |
| its merchant | 3 | You have kept faith with the fen. The price is only courtesy. | Vous avez tenu parole envers le marais. Le prix n’est que de la courtoisie. |
| its merchant | 5 | A guest of the Courts. The fen returns what it took, and a little more. | L’hôte des Cours du Marais. Le marais rend ce qu’il a pris, et un peu plus. |
| its guardian | 1 | Courtesy first. Then your business, if it is brief. | La courtoisie d’abord. Puis vos affaires, si elles sont brèves. |
| its guardian | 3 | The Courts know you. Speak; I will not be the first to break a word. | Les Cours vous connaissent. Parlez ; je ne serai pas le premier à rompre ma parole. |
| its guardian | 5 | The Courts keep a chair for you. Pass, and be well. | Les Cours gardent un siège pour vous. Passez, et portez-vous bien. |
| the Courtier of the Reeds | 1 | A face I was told of. Delighted. | Un visage dont on m’a parlé. Enchanté. |
| the Courtier of the Reeds | 3 | Our arrangements are older than your name. I enjoy them. | Nos arrangements sont plus anciens que votre nom. J’y prends plaisir. |
| the Courtier of the Reeds | 5 | For you I write in my second-finest hand. | Pour vous, j’écris de ma seconde plus belle main. |

### Greetings: Salt Crows

| Speaker | Rank | EN | FR |
|---|---|---|---|
| its merchant | 1 | A face I can price. Welcome. | Un visage que je sais chiffrer. Bienvenue. |
| its merchant | 3 | For the house’s friends: the second price, and the first smile. | Pour les proches de la maison : le second prix, et le premier sourire. |
| its merchant | 5 | A key of your own, and the good shelf. Nothing is owed. | Une clef à vous, et le bon rayon. Rien n’est dû. |
| its guardian | 1 | Every door has a price. Yours I have not set. | Chaque porte a son prix. Le vôtre, je ne l’ai pas fixé. |
| its guardian | 3 | We have done business. Name it. | Nous avons fait affaire. Nommez-le. |
| its guardian | 5 | The door is open. You are paid up, and no one will ask for more. | La porte est ouverte. Vous êtes quitte, et personne ne réclamera davantage. |
| the Cup-Factor | 1 | I have your measure, to the cup. | J’ai votre mesure, à la coupe près. |
| the Cup-Factor | 3 | For you I fill the cup to the brim, and say nothing. | Pour vous, je remplis la coupe à ras bord, et je ne dis rien. |
| the Cup-Factor | 5 | Take the ladle. I will keep the ledger honest. | Prenez la louche. Je tiendrai le registre honnête. |

### Greetings: Ashen Penitents

| Speaker | Rank | EN | FR |
|---|---|---|---|
| its merchant | 1 | The ash knows you. Take what helps; carry what you must. | La cendre vous connaît. Prenez ce qui aide ; portez ce qu’il faut. |
| its merchant | 3 | You carry well. I will lighten the price. | Vous portez bien. J’allège le prix. |
| its merchant | 5 | An honoured guest of the Ash. Here the burden is shared. | Un hôte d’honneur de la Cendre. Ici, le fardeau se partage. |
| its guardian | 1 | Say what you carry, and I will tell you what it weighs. | Dites ce que vous portez, et je vous dirai ce que cela pèse. |
| its guardian | 3 | I have seen you carry. Speak; I will listen. | Je vous ai vu porter. Parlez ; j’écouterai. |
| its guardian | 5 | Pass. What you carry, we carry too. | Passez. Ce que vous portez, nous le portons aussi. |
| the Ember Sister | 1 | Come to the brazier. I know the cold that follows you. | Venez au brasero. Je connais le froid qui vous suit. |
| the Ember Sister | 3 | Your penance moves, they say. Warm yourself. | Votre pénitence avance, dit-on. Réchauffez-vous. |
| the Ember Sister | 5 | The brazier is yours tonight. I will keep the basin warm. | Le brasero est à vous ce soir. Je garde le bassin tiède. |

### The pop-in lines

| Key | EN | FR |
|---|---|---|
| `tower_clan_rank_line` | {clan}: {rank} | {clan} : {rank} |
| `tower_clan_parley_edge` | They know your word: +{n} | On connaît votre parole : +{n} |
| `tower_clan_bargain_edge` | A friend’s price: the cost is lower. | Prix de faveur : le coût baisse. |

### Paste-ready Dart (clan rank)

Insert before `'tower_bargain_title': {` in `lib/l10n/app_strings.dart`. Checked: `dart format`, `flutter analyze`, `french_data_lint_test`, `app_strings_french_typography_test`, `french_address_test` all pass with this block and the mastery block pasted together.

```dart
  'tower_clan_rank_1': {
    AppLanguage.en:
        'Known Face',
    AppLanguage.fr:
        'Visage connu',
  },
  'tower_clan_rank_2': {
    AppLanguage.en:
        'Trusted Hand',
    AppLanguage.fr:
        'Main sûre',
  },
  'tower_clan_rank_3': {
    AppLanguage.en:
        'Friend',
    AppLanguage.fr:
        'Proche',
  },
  'tower_clan_rank_4': {
    AppLanguage.en:
        'Kin',
    AppLanguage.fr:
        'Des nôtres',
  },
  'tower_clan_rank_5': {
    AppLanguage.en:
        'Honoured Guest',
    AppLanguage.fr:
        'Hôte d’honneur',
  },
  'tower_clan_title_dominion': {
    AppLanguage.en:
        'Hand of the Lantern',
    AppLanguage.fr:
        'Main de la Lanterne',
  },
  'tower_clan_title_vigil': {
    AppLanguage.en:
        'Open Eye',
    AppLanguage.fr:
        'Œil ouvert',
  },
  'tower_clan_title_compact': {
    AppLanguage.en:
        'Asked-For Blade',
    AppLanguage.fr:
        'Lame demandée',
  },
  'tower_clan_title_mire': {
    AppLanguage.en:
        'Guest of the Fen',
    AppLanguage.fr:
        'Hôte du marais',
  },
  'tower_clan_title_crows': {
    AppLanguage.en:
        'Keyholder',
    AppLanguage.fr:
        'Porte-clefs',
  },
  'tower_clan_title_penitents': {
    AppLanguage.en:
        'Bearer of Ash',
    AppLanguage.fr:
        'Porte-cendre',
  },
  'tower_greet_dominion_merchant_1': {
    AppLanguage.en:
        'The Lamp knows your face. Browse; the law is the same for all.',
    AppLanguage.fr:
        'La Lanterne connaît votre visage. Regardez\u00a0: la loi est la même pour tous.',
  },
  'tower_greet_dominion_merchant_3': {
    AppLanguage.en:
        'The Lamp counts you among its own. I keep the clean cloth for you.',
    AppLanguage.fr:
        'La Lanterne vous compte parmi les siens. Je garde le linge propre pour vous.',
  },
  'tower_greet_dominion_merchant_5': {
    AppLanguage.en:
        'The Lantern’s honoured guest. Take what you need; the Ledger will understand.',
    AppLanguage.fr:
        'L’hôte d’honneur de la Lanterne. Prenez ce qu’il vous faut\u00a0; le Registre comprendra.',
  },
  'tower_greet_dominion_guardian_1': {
    AppLanguage.en:
        'I know you. Speak, and keep it short.',
    AppLanguage.fr:
        'Je vous connais. Parlez, et faites court.',
  },
  'tower_greet_dominion_guardian_3': {
    AppLanguage.en:
        'You carry the Lamp’s good word. Say what brings you.',
    AppLanguage.fr:
        'Vous portez la bonne parole de la Lanterne. Dites ce qui vous amène.',
  },
  'tower_greet_dominion_guardian_5': {
    AppLanguage.en:
        'Pass, honoured guest. The stair is yours, and the Writ with it.',
    AppLanguage.fr:
        'Passez, hôte d’honneur. L’escalier est à vous, et le Mandat avec.',
  },
  'tower_greet_dominion_bargain_1': {
    AppLanguage.en:
        'Your page is in the ledger. It is a short one.',
    AppLanguage.fr:
        'Votre page est dans le registre. Elle est courte.',
  },
  'tower_greet_dominion_bargain_3': {
    AppLanguage.en:
        'Your page grows. I rule the lines gently for you.',
    AppLanguage.fr:
        'Votre page s’allonge. Je tire les lignes avec douceur.',
  },
  'tower_greet_dominion_bargain_5': {
    AppLanguage.en:
        'Yours is the page I keep open. I enter nothing without asking.',
    AppLanguage.fr:
        'Votre page est celle que je garde ouverte. Je n’y inscris rien sans demander.',
  },
  'tower_greet_vigil_merchant_1': {
    AppLanguage.en:
        'The Watch saw you pass. Take your time; we are awake.',
    AppLanguage.fr:
        'La Veille vous a vu passer. Prenez votre temps\u00a0; nous sommes éveillés.',
  },
  'tower_greet_vigil_merchant_3': {
    AppLanguage.en:
        'Friends of the Watch pay what they can. Rest your eyes here.',
    AppLanguage.fr:
        'Les proches de la Veille paient ce qu’ils peuvent. Reposez vos yeux ici.',
  },
  'tower_greet_vigil_merchant_5': {
    AppLanguage.en:
        'The Watch’s honoured guest. Nothing here is counted against you.',
    AppLanguage.fr:
        'L’hôte d’honneur de la Veille. Rien ici n’est compté contre vous.',
  },
  'tower_greet_vigil_guardian_1': {
    AppLanguage.en:
        'We do not look away. State your business.',
    AppLanguage.fr:
        'Nous ne détournons pas le regard. Dites ce qui vous amène.',
  },
  'tower_greet_vigil_guardian_3': {
    AppLanguage.en:
        'The Watch has your measure. Speak freely.',
    AppLanguage.fr:
        'La Veille a pris votre mesure. Parlez librement.',
  },
  'tower_greet_vigil_guardian_5': {
    AppLanguage.en:
        'Pass. The long watch is yours as much as ours.',
    AppLanguage.fr:
        'Passez. La longue veille est la vôtre autant que la nôtre.',
  },
  'tower_greet_compact_merchant_1': {
    AppLanguage.en:
        'A blade is asked for here, not sold. What do you ask?',
    AppLanguage.fr:
        'On demande une lame ici, on ne l’achète pas. Que demandez-vous\u00a0?',
  },
  'tower_greet_compact_merchant_3': {
    AppLanguage.en:
        'We know your hands. Ask, and ask again.',
    AppLanguage.fr:
        'Nous connaissons vos mains. Demandez, et demandez encore.',
  },
  'tower_greet_compact_merchant_5': {
    AppLanguage.en:
        'The Compact has asked your name. Take what you ask; no one will ask why.',
    AppLanguage.fr:
        'Le Pacte a demandé votre nom. Prenez ce que vous demandez\u00a0; personne ne demandera pourquoi.',
  },
  'tower_greet_compact_guardian_1': {
    AppLanguage.en:
        'Why should I let you by?',
    AppLanguage.fr:
        'Pourquoi vous laisserais-je passer\u00a0?',
  },
  'tower_greet_compact_guardian_3': {
    AppLanguage.en:
        'You have asked well. Ask me again; I will answer.',
    AppLanguage.fr:
        'Vous avez bien demandé. Demandez-moi encore\u00a0; je répondrai.',
  },
  'tower_greet_compact_guardian_5': {
    AppLanguage.en:
        'No one asks why you pass. Go on.',
    AppLanguage.fr:
        'Personne ne demande pourquoi vous passez. Allez.',
  },
  'tower_greet_compact_bargain_1': {
    AppLanguage.en:
        'He signs: I know your hand.',
    AppLanguage.fr:
        'Il signe\u00a0: je connais votre main.',
  },
  'tower_greet_compact_bargain_3': {
    AppLanguage.en:
        'He signs: your hand is steady. Ask what you will.',
    AppLanguage.fr:
        'Il signe\u00a0: votre main est sûre. Demandez ce que vous voulez.',
  },
  'tower_greet_compact_bargain_5': {
    AppLanguage.en:
        'He signs a word for you, and it is the word for anvil.',
    AppLanguage.fr:
        'Il signe un mot pour vous, et c’est celui de l’enclume.',
  },
  'tower_greet_mire_merchant_1': {
    AppLanguage.en:
        'The fen remembers a visitor. Sit; I will pour.',
    AppLanguage.fr:
        'Le marais se souvient des visiteurs. Asseyez-vous\u00a0; je vous sers.',
  },
  'tower_greet_mire_merchant_3': {
    AppLanguage.en:
        'You have kept faith with the fen. The price is only courtesy.',
    AppLanguage.fr:
        'Vous avez tenu parole envers le marais. Le prix n’est que de la courtoisie.',
  },
  'tower_greet_mire_merchant_5': {
    AppLanguage.en:
        'A guest of the Courts. The fen returns what it took, and a little more.',
    AppLanguage.fr:
        'L’hôte des Cours du Marais. Le marais rend ce qu’il a pris, et un peu plus.',
  },
  'tower_greet_mire_guardian_1': {
    AppLanguage.en:
        'Courtesy first. Then your business, if it is brief.',
    AppLanguage.fr:
        'La courtoisie d’abord. Puis vos affaires, si elles sont brèves.',
  },
  'tower_greet_mire_guardian_3': {
    AppLanguage.en:
        'The Courts know you. Speak; I will not be the first to break a word.',
    AppLanguage.fr:
        'Les Cours vous connaissent. Parlez\u00a0; je ne serai pas le premier à rompre ma parole.',
  },
  'tower_greet_mire_guardian_5': {
    AppLanguage.en:
        'The Courts keep a chair for you. Pass, and be well.',
    AppLanguage.fr:
        'Les Cours gardent un siège pour vous. Passez, et portez-vous bien.',
  },
  'tower_greet_mire_bargain_1': {
    AppLanguage.en:
        'A face I was told of. Delighted.',
    AppLanguage.fr:
        'Un visage dont on m’a parlé. Enchanté.',
  },
  'tower_greet_mire_bargain_3': {
    AppLanguage.en:
        'Our arrangements are older than your name. I enjoy them.',
    AppLanguage.fr:
        'Nos arrangements sont plus anciens que votre nom. J’y prends plaisir.',
  },
  'tower_greet_mire_bargain_5': {
    AppLanguage.en:
        'For you I write in my second-finest hand.',
    AppLanguage.fr:
        'Pour vous, j’écris de ma seconde plus belle main.',
  },
  'tower_greet_crows_merchant_1': {
    AppLanguage.en:
        'A face I can price. Welcome.',
    AppLanguage.fr:
        'Un visage que je sais chiffrer. Bienvenue.',
  },
  'tower_greet_crows_merchant_3': {
    AppLanguage.en:
        'For the house’s friends: the second price, and the first smile.',
    AppLanguage.fr:
        'Pour les proches de la maison\u00a0: le second prix, et le premier sourire.',
  },
  'tower_greet_crows_merchant_5': {
    AppLanguage.en:
        'A key of your own, and the good shelf. Nothing is owed.',
    AppLanguage.fr:
        'Une clef à vous, et le bon rayon. Rien n’est dû.',
  },
  'tower_greet_crows_guardian_1': {
    AppLanguage.en:
        'Every door has a price. Yours I have not set.',
    AppLanguage.fr:
        'Chaque porte a son prix. Le vôtre, je ne l’ai pas fixé.',
  },
  'tower_greet_crows_guardian_3': {
    AppLanguage.en:
        'We have done business. Name it.',
    AppLanguage.fr:
        'Nous avons fait affaire. Nommez-le.',
  },
  'tower_greet_crows_guardian_5': {
    AppLanguage.en:
        'The door is open. You are paid up, and no one will ask for more.',
    AppLanguage.fr:
        'La porte est ouverte. Vous êtes quitte, et personne ne réclamera davantage.',
  },
  'tower_greet_crows_bargain_1': {
    AppLanguage.en:
        'I have your measure, to the cup.',
    AppLanguage.fr:
        'J’ai votre mesure, à la coupe près.',
  },
  'tower_greet_crows_bargain_3': {
    AppLanguage.en:
        'For you I fill the cup to the brim, and say nothing.',
    AppLanguage.fr:
        'Pour vous, je remplis la coupe à ras bord, et je ne dis rien.',
  },
  'tower_greet_crows_bargain_5': {
    AppLanguage.en:
        'Take the ladle. I will keep the ledger honest.',
    AppLanguage.fr:
        'Prenez la louche. Je tiendrai le registre honnête.',
  },
  'tower_greet_penitents_merchant_1': {
    AppLanguage.en:
        'The ash knows you. Take what helps; carry what you must.',
    AppLanguage.fr:
        'La cendre vous connaît. Prenez ce qui aide\u00a0; portez ce qu’il faut.',
  },
  'tower_greet_penitents_merchant_3': {
    AppLanguage.en:
        'You carry well. I will lighten the price.',
    AppLanguage.fr:
        'Vous portez bien. J’allège le prix.',
  },
  'tower_greet_penitents_merchant_5': {
    AppLanguage.en:
        'An honoured guest of the Ash. Here the burden is shared.',
    AppLanguage.fr:
        'Un hôte d’honneur de la Cendre. Ici, le fardeau se partage.',
  },
  'tower_greet_penitents_guardian_1': {
    AppLanguage.en:
        'Say what you carry, and I will tell you what it weighs.',
    AppLanguage.fr:
        'Dites ce que vous portez, et je vous dirai ce que cela pèse.',
  },
  'tower_greet_penitents_guardian_3': {
    AppLanguage.en:
        'I have seen you carry. Speak; I will listen.',
    AppLanguage.fr:
        'Je vous ai vu porter. Parlez\u00a0; j’écouterai.',
  },
  'tower_greet_penitents_guardian_5': {
    AppLanguage.en:
        'Pass. What you carry, we carry too.',
    AppLanguage.fr:
        'Passez. Ce que vous portez, nous le portons aussi.',
  },
  'tower_greet_penitents_bargain_1': {
    AppLanguage.en:
        'Come to the brazier. I know the cold that follows you.',
    AppLanguage.fr:
        'Venez au brasero. Je connais le froid qui vous suit.',
  },
  'tower_greet_penitents_bargain_3': {
    AppLanguage.en:
        'Your penance moves, they say. Warm yourself.',
    AppLanguage.fr:
        'Votre pénitence avance, dit-on. Réchauffez-vous.',
  },
  'tower_greet_penitents_bargain_5': {
    AppLanguage.en:
        'The brazier is yours tonight. I will keep the basin warm.',
    AppLanguage.fr:
        'Le brasero est à vous ce soir. Je garde le bassin tiède.',
  },
  'tower_clan_rank_line': {
    AppLanguage.en:
        '{clan}: {rank}',
    AppLanguage.fr:
        '{clan}\u00a0: {rank}',
  },
  'tower_clan_parley_edge': {
    AppLanguage.en:
        'They know your word: +{n}',
    AppLanguage.fr:
        'On connaît votre parole\u00a0: +{n}',
  },
  'tower_clan_bargain_edge': {
    AppLanguage.en:
        'A friend’s price: the cost is lower.',
    AppLanguage.fr:
        'Prix de faveur\u00a0: le coût baisse.',
  },
```
