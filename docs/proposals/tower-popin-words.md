# Tower pop-ins: the ambush banner and the sudden-event card (words)

For UX's v2.10.232. All lines are 45 characters or fewer in EN and FR (the longest FR is 40), so
they fit 320 px. No figure appears in any line. The event's own name and its one line already
exist (`tower_event_<kind>_title`), so the card shows: header, name, teaser.

| Key | EN | FR | Use |
|---|---|---|---|
| `tower_popin_ambush_head` | Ambush! | Embuscade ! | banner header (already `tower_check_ambush`; reuse it) |
| `tower_popin_ambush_line` | The foes strike first. | Les adversaires frappent d’abord. | banner line |
| `tower_popin_sudden_head` | Sudden event | Événement soudain | card header |
| `tower_popin_tease_test` | The stair sets you a test. | L’escalier vous met à l’épreuve. | setback |
| `tower_popin_tease_rival` | Win fast, and skip ahead. | Gagnez vite et sautez des étages. | rival |
| `tower_popin_tease_shortcut` | A shortcut: a tougher guard holds it. | Un raccourci : un garde plus coriace. | shortcut |
| `tower_popin_tease_parley` | A guardian wants a word, not a blow. | Un gardien veut des mots, pas des coups. | parley |
| `tower_popin_tease_merchant` | A lamp, a table, wares for coin. | Une lampe, une table, des marchandises. | merchant |
| `tower_popin_tease_bargain` | Someone names a price, and a prize. | Quelqu’un annonce un prix et un gain. | bargain |

- `tower_popin_ambush_head` is the existing `tower_check_ambush` (« Embuscade ! », with the
  no-break space before the "!"): reuse that key, no new one.
- The ambush line matches `tower_ambush_tag` ("Ambush: foes strike first"), so the banner and
  the tag say the same thing in the same words.
- Rival's teaser says "skip ahead" (« sautez des étages »), not a count, so the number stays Core's.
- The teasers for merchant and bargain echo the doors' lines (`tower_door_merchant_line`,
  `tower_door_bargain_line`); UX may reuse those keys instead if it prefers one source.

## Dart (checked with analyze and the three French tests; not pasted)

```dart
  'tower_popin_ambush_line': {
    AppLanguage.en: 'The foes strike first.',
    AppLanguage.fr: 'Les adversaires frappent d’abord.',
  },
  'tower_popin_sudden_head': {
    AppLanguage.en: 'Sudden event',
    AppLanguage.fr: 'Événement soudain',
  },
  'tower_popin_tease_test': {
    AppLanguage.en: 'The stair sets you a test.',
    AppLanguage.fr: 'L’escalier vous met à l’épreuve.',
  },
  'tower_popin_tease_rival': {
    AppLanguage.en: 'Win fast, and skip ahead.',
    AppLanguage.fr: 'Gagnez vite et sautez des étages.',
  },
  'tower_popin_tease_shortcut': {
    AppLanguage.en: 'A shortcut: a tougher guard holds it.',
    AppLanguage.fr: 'Un raccourci\u00a0: un garde plus coriace.',
  },
  'tower_popin_tease_parley': {
    AppLanguage.en: 'A guardian wants a word, not a blow.',
    AppLanguage.fr: 'Un gardien veut des mots, pas des coups.',
  },
  'tower_popin_tease_merchant': {
    AppLanguage.en: 'A lamp, a table, wares for coin.',
    AppLanguage.fr: 'Une lampe, une table, des marchandises.',
  },
  'tower_popin_tease_bargain': {
    AppLanguage.en: 'Someone names a price, and a prize.',
    AppLanguage.fr: 'Quelqu’un annonce un prix et un gain.',
  },
```
