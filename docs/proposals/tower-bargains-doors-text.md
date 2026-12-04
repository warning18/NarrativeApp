# Tower: six Bargain characters, and the Shrine and Cache doors (text)

Narrative's answer to Core's frame of 4 December 2026 ("fresher doors and
Bargains"). Words only; nothing is wired. Version: none (a docs note; Core pastes
the keys with its PR).

## The six characters

Each belongs to a clan or no one (Core allows up to three clanless; this set has
one). The Tally-Clerk stays #1 with his existing keys (`tower_bargain_*`).

| # | Character | Clan | Deal | Id |
|---|---|---|---|---|
| 1 | The Tally-Clerk (exists) | Dominion (the Salt Ledger) | blood for strength | (none: existing keys) |
| 2 | The Cup-Factor | Salt Crows | blood for coin | `broker` |
| 3 | The Ember Sister | Ashen Penitents | coin for vigour | `ember` |
| 4 | The Last Croupier | no one | a potion for luck | `croupier` |
| 5 | The Deaf Smith | Cinder Compact | a face for a face | `smith` |
| 6 | The Courtier of the Reeds | Mire Courts | a promise | `courtier` |

The Vigil has no character here; the Croupier's deal could be the Vigil's
(a potion for Perception) if Core prefers a clan to a clanless one.

## How the slots read

- `{cost}` and `{gain}` in a body are the character's own `_cost_text` and
  `_gain_text`. I wrote each body so the last line is "Price: {cost}. In return:
  {gain}." and any phrase fits after the colon, so a deal that starts with "+" or
  with a number reads. **If Core fills them with a bare figure instead (for
  example "10%"), tell me and I rewrite the last line.**
- Slots used in the short texts: `{n}` (the figure), `{stat}` (the stat's name:
  Luck or Perception, in the player's language).
- No figure is written into a text: Core sets the numbers by floor band.
- The French uses « mauvais sort » for a Hex, « adversaires » for foes, a non-breaking
  space before `:` `;` `!` `?` `%`, and no gendered participle that depends on the
  player. All of it passes `french_data_lint_test`, `app_strings_french_typography_test`
  and `french_address_test` (checked by pasting the block into `app_strings.dart` and
  reverting).

## Keys

All keys are EN and FR.

### The Cup-Factor (`broker`, Salt Crows)

| Key | EN | FR |
|---|---|---|
| `tower_bargain_broker_title` | The Cup-Factor | Le Facteur à la coupe |
| `tower_bargain_broker_body` | A Crow factor with a ladle and a long ledger. He prices blood by the cup and swears it is the only honest coin on the stair. / Price: {cost}. In return: {gain}. | Un facteur des Corneilles de Sel, une louche à la main, un long registre sous le bras. Il compte le sang à la coupe et jure que c’est la seule monnaie honnête de l’escalier. / Prix : {cost}. En échange : {gain}. |
| `tower_bargain_broker_gain_text` | +{n} coins | +{n} pièces |
| `tower_bargain_broker_cost_text` | {n} less maximum health, for the climb | {n} de santé maximale en moins, pour l’ascension |
| `tower_bargain_broker_accept` | Sell | Vendre |
| `tower_bargain_broker_refuse` | Keep it | Garder |
| `tower_bargain_broker_refuse_text` | You keep your blood. | Vous gardez votre sang. |
| `tower_event_bargain_broker_taken` | The cup goes in, the coins come up. | La coupe plonge, les pièces remontent. |
| `tower_event_bargain_broker_refused` | You walk past the ladle. | Vous passez devant la louche. |

### The Ember Sister (`ember`, Ashen Penitents)

| Key | EN | FR |
|---|---|---|
| `tower_bargain_ember_title` | The Ember Sister | La Sœur de braise |
| `tower_bargain_ember_body` | A Penitent keeps a brazier on the landing and a basin beside it. She sells warmth, and calls your coins a penance she is collecting on your behalf. / Price: {cost}. In return: {gain}. | Une Pénitente garde un brasero sur le palier et un bassin à côté. Elle vend de la chaleur et appelle vos pièces une pénitence qu’elle collecte à votre place. / Prix : {cost}. En échange : {gain}. |
| `tower_bargain_ember_gain_text` | heals {n}% of your health | rend {n} % de votre santé |
| `tower_bargain_ember_cost_text` | {n} coins | {n} pièces |
| `tower_bargain_ember_accept` | Pay | Payer |
| `tower_bargain_ember_refuse` | Walk on | Passer |
| `tower_bargain_ember_refuse_text` | The brazier burns for whoever comes next. | Le brasero brûlera pour celui qui suit. |
| `tower_event_bargain_ember_taken` | The warmth goes in. The coin goes out. | La chaleur entre. La pièce sort. |
| `tower_event_bargain_ember_refused` | You leave her a warm basin and no coin. | Vous lui laissez un bassin tiède et pas une pièce. |

### The Last Croupier (`croupier`, no one)

| Key | EN | FR |
|---|---|---|
| `tower_bargain_croupier_title` | The Last Croupier | Le Dernier Croupier |
| `tower_bargain_croupier_body` | A dealer in a good coat, long dead, still keeps a table nobody else can see. He shuffles a worn deck and takes a potion as his stake. / Price: {cost}. In return: {gain}. | Un croupier en bel habit, mort depuis longtemps, tient encore une table que personne d’autre ne voit. Il bat un jeu usé et prend une potion pour mise. / Prix : {cost}. En échange : {gain}. |
| `tower_bargain_croupier_gain_text` | +1 {stat}, for the climb | +1 {stat}, pour l’ascension |
| `tower_bargain_croupier_cost_text` | one potion from your bag | une potion de votre sac |
| `tower_bargain_croupier_accept` | Sit | S’asseoir |
| `tower_bargain_croupier_refuse` | Stand | Rester debout |
| `tower_bargain_croupier_refuse_text` | The cards are gathered. The table is gone. | Les cartes sont ramassées. La table a disparu. |
| `tower_event_bargain_croupier_taken` | He deals. Something turns in your favour. | Il distribue. Quelque chose tourne en votre faveur. |
| `tower_event_bargain_croupier_refused` | He shrugs and deals to no one. | Il hausse les épaules et distribue à personne. |

### The Deaf Smith (`smith`, Cinder Compact)

| Key | EN | FR |
|---|---|---|
| `tower_bargain_smith_title` | The Deaf Smith | Le Forgeron sourd |
| `tower_bargain_smith_body` | A smith of the Anvil-Deaf sits at a cold forge and speaks only in signs. He will wear down your weakest face to cut the strongest one deeper. / Price: {cost}. In return: {gain}. | Un forgeron des Sourds de l’Enclume, assis devant une forge froide, ne parle qu’en signes. Il usera votre face la plus faible pour creuser la plus forte. / Prix : {cost}. En échange : {gain}. |
| `tower_bargain_smith_gain_text` | your best Attack face gains {n} | votre meilleure face d’Attaque gagne {n} |
| `tower_bargain_smith_cost_text` | your weakest face loses {n} | votre face la plus faible perd {n} |
| `tower_bargain_smith_accept` | Strike | Frapper |
| `tower_bargain_smith_refuse` | Shake your head | Secouer la tête |
| `tower_bargain_smith_refuse_text` | He nods and goes back to the cold forge. | Il hoche la tête et retourne à sa forge froide. |
| `tower_event_bargain_smith_taken` | The hammer falls once, in silence. | Le marteau tombe une fois, dans le silence. |
| `tower_event_bargain_smith_refused` | He signs a word you do not know. | Il signe un mot que vous ne connaissez pas. |

### The Courtier of the Reeds (`courtier`, Mire Courts)

| Key | EN | FR |
|---|---|---|
| `tower_bargain_courtier_title` | The Courtier of the Reeds | Le Courtisan des roseaux |
| `tower_bargain_courtier_body` | A courtier of the Mire waits on the landing, perfectly polite. He will lend you strength now, and write down, in a very fine hand, what the stair will want back. / Price: {cost}. In return: {gain}. | Un courtisan des Cours du Marais attend sur le palier, d’une politesse parfaite. Il vous prête de la force dès maintenant et note, d’une écriture très fine, ce que l’escalier voudra en retour. / Prix : {cost}. En échange : {gain}. |
| `tower_bargain_courtier_gain_text` | {n} more maximum health, for the climb | {n} de santé maximale en plus, pour l’ascension |
| `tower_bargain_courtier_cost_text` | a Hex on the next floor: its foes grow stronger | un mauvais sort sur l’étage suivant : ses adversaires se renforcent |
| `tower_bargain_courtier_accept` | Promise | Promettre |
| `tower_bargain_courtier_refuse` | Decline | Décliner |
| `tower_bargain_courtier_refuse_text` | He bows. Nothing is owed. | Il s’incline. Rien n’est dû. |
| `tower_event_bargain_courtier_taken` | The promise is written. It will be collected. | La promesse est écrite. Elle sera réclamée. |
| `tower_event_bargain_courtier_refused` | He bows, and writes your refusal down too. | Il s’incline et note aussi votre refus. |

### Door: Shrine (`shrine`)

| Key | EN | FR |
|---|---|---|
| `tower_door_shrine` | Shrine | Oratoire |
| `tower_door_shrine_line` | A candle someone left lit, and room to kneel. | Une bougie laissée allumée, et de quoi s’agenouiller. |
| `tower_door_shrine_taken` | The candle steadies, and so do you. | La flamme se calme, et vous aussi. |

### Door: Cache (`cache`)

| Key | EN | FR |
|---|---|---|
| `tower_door_cache` | Cache | Cachette |
| `tower_door_cache_line` | A loose stone, and something behind it. | Une pierre qui bouge, et quelque chose derrière. |
| `tower_door_cache_taken` | Coins, left by someone who did not come back for them. | Des pièces, laissées par quelqu’un qui n’est pas revenu les chercher. |


## One door line to change

`tower_door_bargain_line` ("A price paid in something other than coin.") is wrong
for two of the six: the Cup-Factor *pays* coin, and the Ember Sister *takes* coin.
Proposed replacement:

| Key | EN | FR |
|---|---|---|
| `tower_door_bargain_line` | Someone names a price, and a prize. | Quelqu’un annonce un prix, et un gain. |

## Notes: deals and tone

- **Fits the Tower's voice:** all six. Each has one object (a ladle, a brazier, a worn
  deck, a cold forge, a very fine hand) and a clan's logic (the Crows price everything,
  the Penitents collect, the Compact is silent and exact, the Mire is polite and
  never the first to break a bargain, the Dominion keeps a ledger).
- **Needs a guard (Core):** the Croupier takes "one potion from your bag", so the deal
  is not offered when the bag holds none; the Smith needs a face to lose, so it is
  not offered when every face is already at its floor. If either is dealt anyway, I
  would rather the character *did not appear* than a button be disabled.
- **Overlap:** the Ember Sister's heal and the Shrine's heal are close. They differ in
  price and in tone (a penance paid in coin; a candle that asks nothing), so I keep
  both, but they should not be dealt on the same fork.
- **A thin deal:** blood for coin at floors 1 to 10 (−8% for +8 coins) reads as the
  weakest of the six; if Core agrees, the Cup-Factor could be limited to floors 11 and
  up, or his coin raised. That is a number, so it is Core's.
- **The promise (the Courtier):** a Hex shown on the next floor is exactly the game's
  Hex; "Mauvais sort" and the red tag already exist. No new word.
- **Optional, not written:** a line for a player sworn to the character's clan (as the
  merchant has "half price"): a Crow gets the ladle filled to the brim, a Penitent gets
  a second cup. It would make a clan oath mean something at a bargain. Say if you want it.

## Doors: floor-4 tone

Floor 4 is early, low-stakes and a little hopeful, and it always draws from
event, store and Rest. The Shrine and the Cache are written for that: neither
threatens, and the Shrine's one line works for both of its outcomes (it heals and
lifts a Hex, or blesses the next fight). If Core wants a separate line for each
outcome, I will add `tower_door_shrine_taken_bless`.

## Ready-to-paste block

Pasted into `lib/l10n/app_strings.dart` (before `tower_bargain_title`) and
checked: `flutter analyze` clean; the French lint, typography and address tests pass.

```dart
  'tower_bargain_broker_title': {
    AppLanguage.en:
        'The Cup-Factor',
    AppLanguage.fr:
        'Le Facteur à la coupe',
  },
  'tower_bargain_broker_body': {
    AppLanguage.en:
        'A Crow factor with a ladle and a long ledger. He prices blood by the cup and swears it is the only honest coin on the stair.\nPrice: {cost}. In return: {gain}.',
    AppLanguage.fr:
        'Un facteur des Corneilles de Sel, une louche à la main, un long registre sous le bras. Il compte le sang à la coupe et jure que c’est la seule monnaie honnête de l’escalier.\nPrix\u00a0: {cost}. En échange\u00a0: {gain}.',
  },
  'tower_bargain_broker_gain_text': {
    AppLanguage.en:
        '+{n} coins',
    AppLanguage.fr:
        '+{n} pièces',
  },
  'tower_bargain_broker_cost_text': {
    AppLanguage.en:
        '{n} less maximum health, for the climb',
    AppLanguage.fr:
        '{n} de santé maximale en moins, pour l’ascension',
  },
  'tower_bargain_broker_accept': {
    AppLanguage.en:
        'Sell',
    AppLanguage.fr:
        'Vendre',
  },
  'tower_bargain_broker_refuse': {
    AppLanguage.en:
        'Keep it',
    AppLanguage.fr:
        'Garder',
  },
  'tower_bargain_broker_refuse_text': {
    AppLanguage.en:
        'You keep your blood.',
    AppLanguage.fr:
        'Vous gardez votre sang.',
  },
  'tower_event_bargain_broker_taken': {
    AppLanguage.en:
        'The cup goes in, the coins come up.',
    AppLanguage.fr:
        'La coupe plonge, les pièces remontent.',
  },
  'tower_event_bargain_broker_refused': {
    AppLanguage.en:
        'You walk past the ladle.',
    AppLanguage.fr:
        'Vous passez devant la louche.',
  },
  'tower_bargain_ember_title': {
    AppLanguage.en:
        'The Ember Sister',
    AppLanguage.fr:
        'La Sœur de braise',
  },
  'tower_bargain_ember_body': {
    AppLanguage.en:
        'A Penitent keeps a brazier on the landing and a basin beside it. She sells warmth, and calls your coins a penance she is collecting on your behalf.\nPrice: {cost}. In return: {gain}.',
    AppLanguage.fr:
        'Une Pénitente garde un brasero sur le palier et un bassin à côté. Elle vend de la chaleur et appelle vos pièces une pénitence qu’elle collecte à votre place.\nPrix\u00a0: {cost}. En échange\u00a0: {gain}.',
  },
  'tower_bargain_ember_gain_text': {
    AppLanguage.en:
        'heals {n}% of your health',
    AppLanguage.fr:
        'rend {n}\u00a0% de votre santé',
  },
  'tower_bargain_ember_cost_text': {
    AppLanguage.en:
        '{n} coins',
    AppLanguage.fr:
        '{n} pièces',
  },
  'tower_bargain_ember_accept': {
    AppLanguage.en:
        'Pay',
    AppLanguage.fr:
        'Payer',
  },
  'tower_bargain_ember_refuse': {
    AppLanguage.en:
        'Walk on',
    AppLanguage.fr:
        'Passer',
  },
  'tower_bargain_ember_refuse_text': {
    AppLanguage.en:
        'The brazier burns for whoever comes next.',
    AppLanguage.fr:
        'Le brasero brûlera pour celui qui suit.',
  },
  'tower_event_bargain_ember_taken': {
    AppLanguage.en:
        'The warmth goes in. The coin goes out.',
    AppLanguage.fr:
        'La chaleur entre. La pièce sort.',
  },
  'tower_event_bargain_ember_refused': {
    AppLanguage.en:
        'You leave her a warm basin and no coin.',
    AppLanguage.fr:
        'Vous lui laissez un bassin tiède et pas une pièce.',
  },
  'tower_bargain_croupier_title': {
    AppLanguage.en:
        'The Last Croupier',
    AppLanguage.fr:
        'Le Dernier Croupier',
  },
  'tower_bargain_croupier_body': {
    AppLanguage.en:
        'A dealer in a good coat, long dead, still keeps a table nobody else can see. He shuffles a worn deck and takes a potion as his stake.\nPrice: {cost}. In return: {gain}.',
    AppLanguage.fr:
        'Un croupier en bel habit, mort depuis longtemps, tient encore une table que personne d’autre ne voit. Il bat un jeu usé et prend une potion pour mise.\nPrix\u00a0: {cost}. En échange\u00a0: {gain}.',
  },
  'tower_bargain_croupier_gain_text': {
    AppLanguage.en:
        '+1 {stat}, for the climb',
    AppLanguage.fr:
        '+1 {stat}, pour l’ascension',
  },
  'tower_bargain_croupier_cost_text': {
    AppLanguage.en:
        'one potion from your bag',
    AppLanguage.fr:
        'une potion de votre sac',
  },
  'tower_bargain_croupier_accept': {
    AppLanguage.en:
        'Sit',
    AppLanguage.fr:
        'S’asseoir',
  },
  'tower_bargain_croupier_refuse': {
    AppLanguage.en:
        'Stand',
    AppLanguage.fr:
        'Rester debout',
  },
  'tower_bargain_croupier_refuse_text': {
    AppLanguage.en:
        'The cards are gathered. The table is gone.',
    AppLanguage.fr:
        'Les cartes sont ramassées. La table a disparu.',
  },
  'tower_event_bargain_croupier_taken': {
    AppLanguage.en:
        'He deals. Something turns in your favour.',
    AppLanguage.fr:
        'Il distribue. Quelque chose tourne en votre faveur.',
  },
  'tower_event_bargain_croupier_refused': {
    AppLanguage.en:
        'He shrugs and deals to no one.',
    AppLanguage.fr:
        'Il hausse les épaules et distribue à personne.',
  },
  'tower_bargain_smith_title': {
    AppLanguage.en:
        'The Deaf Smith',
    AppLanguage.fr:
        'Le Forgeron sourd',
  },
  'tower_bargain_smith_body': {
    AppLanguage.en:
        'A smith of the Anvil-Deaf sits at a cold forge and speaks only in signs. He will wear down your weakest face to cut the strongest one deeper.\nPrice: {cost}. In return: {gain}.',
    AppLanguage.fr:
        'Un forgeron des Sourds de l’Enclume, assis devant une forge froide, ne parle qu’en signes. Il usera votre face la plus faible pour creuser la plus forte.\nPrix\u00a0: {cost}. En échange\u00a0: {gain}.',
  },
  'tower_bargain_smith_gain_text': {
    AppLanguage.en:
        'your best Attack face gains {n}',
    AppLanguage.fr:
        'votre meilleure face d’Attaque gagne {n}',
  },
  'tower_bargain_smith_cost_text': {
    AppLanguage.en:
        'your weakest face loses {n}',
    AppLanguage.fr:
        'votre face la plus faible perd {n}',
  },
  'tower_bargain_smith_accept': {
    AppLanguage.en:
        'Strike',
    AppLanguage.fr:
        'Frapper',
  },
  'tower_bargain_smith_refuse': {
    AppLanguage.en:
        'Shake your head',
    AppLanguage.fr:
        'Secouer la tête',
  },
  'tower_bargain_smith_refuse_text': {
    AppLanguage.en:
        'He nods and goes back to the cold forge.',
    AppLanguage.fr:
        'Il hoche la tête et retourne à sa forge froide.',
  },
  'tower_event_bargain_smith_taken': {
    AppLanguage.en:
        'The hammer falls once, in silence.',
    AppLanguage.fr:
        'Le marteau tombe une fois, dans le silence.',
  },
  'tower_event_bargain_smith_refused': {
    AppLanguage.en:
        'He signs a word you do not know.',
    AppLanguage.fr:
        'Il signe un mot que vous ne connaissez pas.',
  },
  'tower_bargain_courtier_title': {
    AppLanguage.en:
        'The Courtier of the Reeds',
    AppLanguage.fr:
        'Le Courtisan des roseaux',
  },
  'tower_bargain_courtier_body': {
    AppLanguage.en:
        'A courtier of the Mire waits on the landing, perfectly polite. He will lend you strength now, and write down, in a very fine hand, what the stair will want back.\nPrice: {cost}. In return: {gain}.',
    AppLanguage.fr:
        'Un courtisan des Cours du Marais attend sur le palier, d’une politesse parfaite. Il vous prête de la force dès maintenant et note, d’une écriture très fine, ce que l’escalier voudra en retour.\nPrix\u00a0: {cost}. En échange\u00a0: {gain}.',
  },
  'tower_bargain_courtier_gain_text': {
    AppLanguage.en:
        '{n} more maximum health, for the climb',
    AppLanguage.fr:
        '{n} de santé maximale en plus, pour l’ascension',
  },
  'tower_bargain_courtier_cost_text': {
    AppLanguage.en:
        'a Hex on the next floor: its foes grow stronger',
    AppLanguage.fr:
        'un mauvais sort sur l’étage suivant\u00a0: ses adversaires se renforcent',
  },
  'tower_bargain_courtier_accept': {
    AppLanguage.en:
        'Promise',
    AppLanguage.fr:
        'Promettre',
  },
  'tower_bargain_courtier_refuse': {
    AppLanguage.en:
        'Decline',
    AppLanguage.fr:
        'Décliner',
  },
  'tower_bargain_courtier_refuse_text': {
    AppLanguage.en:
        'He bows. Nothing is owed.',
    AppLanguage.fr:
        'Il s’incline. Rien n’est dû.',
  },
  'tower_event_bargain_courtier_taken': {
    AppLanguage.en:
        'The promise is written. It will be collected.',
    AppLanguage.fr:
        'La promesse est écrite. Elle sera réclamée.',
  },
  'tower_event_bargain_courtier_refused': {
    AppLanguage.en:
        'He bows, and writes your refusal down too.',
    AppLanguage.fr:
        'Il s’incline et note aussi votre refus.',
  },
  'tower_door_shrine': {
    AppLanguage.en:
        'Shrine',
    AppLanguage.fr:
        'Oratoire',
  },
  'tower_door_shrine_line': {
    AppLanguage.en:
        'A candle someone left lit, and room to kneel.',
    AppLanguage.fr:
        'Une bougie laissée allumée, et de quoi s’agenouiller.',
  },
  'tower_door_shrine_taken': {
    AppLanguage.en:
        'The candle steadies, and so do you.',
    AppLanguage.fr:
        'La flamme se calme, et vous aussi.',
  },
  'tower_door_cache': {
    AppLanguage.en:
        'Cache',
    AppLanguage.fr:
        'Cachette',
  },
  'tower_door_cache_line': {
    AppLanguage.en:
        'A loose stone, and something behind it.',
    AppLanguage.fr:
        'Une pierre qui bouge, et quelque chose derrière.',
  },
  'tower_door_cache_taken': {
    AppLanguage.en:
        'Coins, left by someone who did not come back for them.',
    AppLanguage.fr:
        'Des pièces, laissées par quelqu’un qui n’est pas revenu les chercher.',
  },
```
