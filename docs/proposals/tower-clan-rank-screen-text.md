# Tower: clan rank screen text (for UX, from the pictures on claude/ux-2-clan-rank-pictures)

Words for the lines UX marked as drafts in `docs/ux-shots/round-clan-rank/`: the Clans page,
"what the next rank opens", and the start-sworn card. No figure appears in any line; the
rank number and the counts are slots. The gold strips keep the lines already on main
(`tower_clan_parley_edge` "They know your word: +{n}", `tower_clan_bargain_edge`
"A friend’s price: the cost is lower."), which read well in the pictures; the rank seal
reuses `tower_mastery_seal` ("Rank {n}").

## How "what the next rank opens" is built

`tower_clan_next_at` is the frame, `tower_clan_next_<1-5>` fills `{what}`. The five lines
are lower-case and end with a full stop, so the frame reads "At rank 3: its Bargain costs
less." and « Au rang 3 : son marché coûte moins cher. ». The rank-2 line says the
guardian gives your parley *more weight*, not "+1", so the figure stays Core's.

| Key | EN | FR | Where |
|---|---|---|---|
| `tower_clans_tab` | Clans | Clans | Tab title. |
| `tower_clans_intro` | Oaths, gifts, Bargains and parleys earn a clan’s favour. | Serments, dons, marchés et pourparlers gagnent la faveur d’un clan. | Under the tab title. |
| `tower_clan_unknown` | Unknown | Inconnu | Rank label before rank 1. |
| `tower_clan_to_go` | {n} to go | encore {n} | After "have / need". |
| `tower_clan_next_at` | At rank {n}: {what} | Au rang {n} : {what} | Frame for the five lines below. |
| `tower_clan_next_1` | its people greet you. | on vous y salue. | What rank 1 opens ({what}). |
| `tower_clan_next_2` | its guardian gives your parley more weight. | son gardien donne plus de poids à votre parole. | Rank 2. |
| `tower_clan_next_3` | its Bargain costs less. | son marché coûte moins cher. | Rank 3. |
| `tower_clan_next_4` | you may begin a climb sworn to it. | vous pouvez commencer l’ascension sous son serment. | Rank 4. |
| `tower_clan_next_5` | its title and its emblem. | son titre et son emblème. | Rank 5. |
| `tower_clan_sworn_title` | Swear at the start? | Prêter serment au départ ? | Start-of-climb card heading. |
| `tower_clan_sworn_hint` | A clan that counts you as its own may take your oath before the climb: its die is in your bag from the first floor. | Un clan qui vous compte parmi les siens peut recevoir votre serment avant l’ascension : son dé est dans votre sac dès le premier étage. | Under the heading. |
| `tower_clan_sworn_none` | No oath: swear on the way up | Aucun serment : jurez en chemin | The default choice. |

## Notes for UX

- The per-clan lines on the start-sworn card (« Lamps lit, books closed… ») are existing
  clan text; I did not reword them here.
- The pictures show clan ids ("dominion", "mire") because factions.json was not loaded:
  the app uses the short names (Dominion, Veille, Pacte, Marais, Corneilles, Pénitents).
- « Inconnu » is the label for a clan with no rank yet.

## Dart (paste before `'tower_bargain_title': {`; checked with analyze and the three French tests)

```dart
  'tower_clans_tab': {
    AppLanguage.en: 'Clans',
    AppLanguage.fr:
        'Clans',
  },
  'tower_clans_intro': {
    AppLanguage.en: 'Oaths, gifts, Bargains and parleys earn a clan’s favour.',
    AppLanguage.fr:
        'Serments, dons, marchés et pourparlers gagnent la faveur d’un clan.',
  },
  'tower_clan_unknown': {
    AppLanguage.en: 'Unknown',
    AppLanguage.fr:
        'Inconnu',
  },
  'tower_clan_to_go': {
    AppLanguage.en: '{n} to go',
    AppLanguage.fr:
        'encore {n}',
  },
  'tower_clan_next_at': {
    AppLanguage.en: 'At rank {n}: {what}',
    AppLanguage.fr:
        'Au rang {n}\u00a0: {what}',
  },
  'tower_clan_next_1': {
    AppLanguage.en: 'its people greet you.',
    AppLanguage.fr:
        'on vous y salue.',
  },
  'tower_clan_next_2': {
    AppLanguage.en: 'its guardian gives your parley more weight.',
    AppLanguage.fr:
        'son gardien donne plus de poids à votre parole.',
  },
  'tower_clan_next_3': {
    AppLanguage.en: 'its Bargain costs less.',
    AppLanguage.fr:
        'son marché coûte moins cher.',
  },
  'tower_clan_next_4': {
    AppLanguage.en: 'you may begin a climb sworn to it.',
    AppLanguage.fr:
        'vous pouvez commencer l’ascension sous son serment.',
  },
  'tower_clan_next_5': {
    AppLanguage.en: 'its title and its emblem.',
    AppLanguage.fr:
        'son titre et son emblème.',
  },
  'tower_clan_sworn_title': {
    AppLanguage.en: 'Swear at the start?',
    AppLanguage.fr:
        'Prêter serment au départ\u00a0?',
  },
  'tower_clan_sworn_hint': {
    AppLanguage.en: 'A clan that counts you as its own may take your oath before the climb: its die is in your bag from the first floor.',
    AppLanguage.fr:
        'Un clan qui vous compte parmi les siens peut recevoir votre serment avant l’ascension\u00a0: son dé est dans votre sac dès le premier étage.',
  },
  'tower_clan_sworn_none': {
    AppLanguage.en: 'No oath: swear on the way up',
    AppLanguage.fr:
        'Aucun serment\u00a0: jurez en chemin',
  },
```
