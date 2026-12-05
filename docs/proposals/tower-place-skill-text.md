# Tower: "Place your new skill", the final words

For UX's step on `claude/ux-2-place-skill` (v2.10.175): the ten `tower_place_*` keys, keys and
placeholders unchanged (`{n}` the face number, `{what}` the lost thing's name).

## What I changed, and why

UX's drafts already read well; nine stay as they are. One changes:

- `tower_place_lost` (French): « {what} est perdue pour le reste de l’ascension. » becomes
  « Vous perdez {what} pour le reste de l’ascension. ». `{what}` is a skill's name with its tier
  (« Boule de feu 2 », feminine) or a number face (« Attaque 3 », « Coup 4 »), so a participle
  that agrees with it (« perdue ») would be wrong for half of them. « Vous perdez … » has no
  agreement and reads the same for a skill and for a number face. The English line already
  works for both ("Ember Slash 3 is lost…", "Attack 3 is lost…").

`tower_place_keep_note` ("The new skill is lost too.") agrees with « compétence » only, which is
fixed, so it stays.

## Final lines

| Key | EN | FR |
|---|---|---|
| `tower_place_title` | Place your new skill | Placez votre nouvelle compétence |
| `tower_place_hint` | Tap a face to put it there. Locked faces keep their skill. | Touchez une face pour l’y placer. Les faces verrouillées gardent leur compétence. |
| `tower_place_confirm` | Place it here | La placer ici |
| `tower_place_decide` | Let the die decide | Laisser le dé décider |
| `tower_place_keep` | Keep my die as it is | Garder mon dé tel quel |
| `tower_place_keep_note` | The new skill is lost too. | La nouvelle compétence est perdue aussi. |
| `tower_place_replaced` | Face {n} is replaced | La face {n} est remplacée |
| `tower_place_lost` | {what} is lost for the rest of the climb. | Vous perdez {what} pour le reste de l’ascension. |
| `tower_place_open` | Face {n} is open: nothing is lost. | La face {n} est libre : rien n’est perdu. |
| `tower_place_locked` | Locked: the die’s own skill. | Verrouillée : la compétence propre du dé. |

## Dart (replaces the ten provisional entries in `lib/l10n/app_strings.dart`; checked with analyze and the three French tests)

```dart
  'tower_place_title': {
    AppLanguage.en: 'Place your new skill',
    AppLanguage.fr:
        'Placez votre nouvelle compétence',
  },
  'tower_place_hint': {
    AppLanguage.en: 'Tap a face to put it there. Locked faces keep their skill.',
    AppLanguage.fr:
        'Touchez une face pour l’y placer. Les faces verrouillées gardent leur compétence.',
  },
  'tower_place_confirm': {
    AppLanguage.en: 'Place it here',
    AppLanguage.fr:
        'La placer ici',
  },
  'tower_place_decide': {
    AppLanguage.en: 'Let the die decide',
    AppLanguage.fr:
        'Laisser le dé décider',
  },
  'tower_place_keep': {
    AppLanguage.en: 'Keep my die as it is',
    AppLanguage.fr:
        'Garder mon dé tel quel',
  },
  'tower_place_keep_note': {
    AppLanguage.en: 'The new skill is lost too.',
    AppLanguage.fr:
        'La nouvelle compétence est perdue aussi.',
  },
  'tower_place_replaced': {
    AppLanguage.en: 'Face {n} is replaced',
    AppLanguage.fr:
        'La face {n} est remplacée',
  },
  'tower_place_lost': {
    AppLanguage.en: '{what} is lost for the rest of the climb.',
    AppLanguage.fr:
        'Vous perdez {what} pour le reste de l’ascension.',
  },
  'tower_place_open': {
    AppLanguage.en: 'Face {n} is open: nothing is lost.',
    AppLanguage.fr:
        'La face {n} est libre\u00a0: rien n’est perdu.',
  },
  'tower_place_locked': {
    AppLanguage.en: 'Locked: the die’s own skill.',
    AppLanguage.fr:
        'Verrouillée\u00a0: la compétence propre du dé.',
  },
```
