# Tower: clans and callings open, the words for PR #1420

Review of Core's new strings and the refund notes for the flip PR. No figure is written in any
line: the refund count is the slot `{n}`.

## Review

- **Settings rows** (`tower_clans_open_setting_*`, `tower_callings_open_setting_*`): Core's drafts
  were close. Two small fixes: the clans line said "no clan is bought" after "Every clan is open"
  (now "none is bought"), and the callings line said "can climb from the first climb" (now "are
  open from the first climb"), which also fixes the French « peuvent grimper ». Titles unchanged.
- **Shop unlock lines** (`tower_unlock_crows`, `_vigil`, `_compact`: "Can be offered: …", and
  `tower_unlock_cleric`, `_ranger`: "Begin as a …"): they read well and stay as they are. They are
  the lines shown while the switches are off; when a switch is on, the shop does not offer these
  unlocks any more, so nothing needs rewording for that case. There is no separate
  "unlock a clan/calling" hint in the strings.

## The refund notes (one per switch, for the flip PR)

`{n}` is the number of marks given back (Core fills it: up to the clans' or the callings' cost).
« rendues » follows « marques », which is plural in every case Core can produce but one: if the
refund can be exactly one mark, tell me and I add a singular key.

| Key | EN | FR |
|---|---|---|
| `tower_clans_open_setting_title` | Tower: clans from your hero (trial) | Tour : les clans selon votre héros (essai) |
| `tower_clans_open_setting_desc` | Every clan is open: a climb meets the clans behind your people and your calling, as in the story, and none is bought with marks. Applies from the next climb. | Tous les clans sont ouverts : une ascension rencontre les clans qui soutiennent votre peuple et votre vocation, comme dans l’histoire, et aucun ne s’achète avec des marques. S’applique dès la prochaine ascension. |
| `tower_callings_open_setting_title` | Tower: every calling open (trial) | Tour : toutes les vocations ouvertes (essai) |
| `tower_callings_open_setting_desc` | All five callings are open from the first climb, for every people; none is bought with marks. Applies from the next climb. | Les cinq vocations sont ouvertes dès la première ascension, pour tous les peuples ; aucune ne s’achète avec des marques. S’applique dès la prochaine ascension. |
| `tower_clans_open_refund` | Clans you had bought are refunded: {n} marks back. | Les clans que vous aviez achetés vous sont remboursés : {n} marques rendues. |
| `tower_callings_open_refund` | Callings you had bought are refunded: {n} marks back. | Les vocations que vous aviez achetées vous sont remboursées : {n} marques rendues. |

## Dart (replaces Core's four Settings entries and adds the two refund notes; checked on a copy of `claude/core-clans`: analyze and the three French tests plus `test/tower_clans_open_test.dart` pass)

```dart
  'tower_clans_open_setting_title': {
    AppLanguage.en:
        'Tower: clans from your hero (trial)',
    AppLanguage.fr:
        'Tour\u00a0: les clans selon votre héros (essai)',
  },
  'tower_clans_open_setting_desc': {
    AppLanguage.en:
        'Every clan is open: a climb meets the clans behind your people and your calling, as in the story, and none is bought with marks. Applies from the next climb.',
    AppLanguage.fr:
        'Tous les clans sont ouverts\u00a0: une ascension rencontre les clans qui soutiennent votre peuple et votre vocation, comme dans l’histoire, et aucun ne s’achète avec des marques. S’applique dès la prochaine ascension.',
  },
  'tower_callings_open_setting_title': {
    AppLanguage.en:
        'Tower: every calling open (trial)',
    AppLanguage.fr:
        'Tour\u00a0: toutes les vocations ouvertes (essai)',
  },
  'tower_callings_open_setting_desc': {
    AppLanguage.en:
        'All five callings are open from the first climb, for every people; none is bought with marks. Applies from the next climb.',
    AppLanguage.fr:
        'Les cinq vocations sont ouvertes dès la première ascension, pour tous les peuples\u00a0; aucune ne s’achète avec des marques. S’applique dès la prochaine ascension.',
  },
  'tower_clans_open_refund': {
    AppLanguage.en:
        'Clans you had bought are refunded: {n} marks back.',
    AppLanguage.fr:
        'Les clans que vous aviez achetés vous sont remboursés\u00a0: {n} marques rendues.',
  },
  'tower_callings_open_refund': {
    AppLanguage.en:
        'Callings you had bought are refunded: {n} marks back.',
    AppLanguage.fr:
        'Les vocations que vous aviez achetées vous sont remboursées\u00a0: {n} marques rendues.',
  },
```
