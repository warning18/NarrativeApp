# Tower: two short hints from the playtest (for v2.10.159)

Text only. No figures; slots only where the screen already holds the number.

## 1. Perception shows the foes' dice

For the "?" dice and the arrival pop-in. The "?" says *you cannot read it yet*; the
line says what lets you.

| Use | EN | FR |
|---|---|---|
| `tower_perception_dice_hint` (short, under or beside the "?") | Perception shows their dice. | La Perception révèle leurs dés. |
| `tower_perception_dice_hint_long` (arrival pop-in) | Not yet legible. Enough Perception, and their dice show. | Pas encore lisible. Avec assez de Perception, leurs dés se montrent. |

"Enough" follows the existing `perception_desc` wording (more Perception than the foe's
Guile), so no number is named.

## 2. Why the Perks tab is locked

Facts from UX (code: a perk can be bought only once every Unlock is bought; a perk
already owned can always be worn). The tab is « Atouts »; its siblings are « Déblocages »
and « Apparences ». No slot is needed.

| Use | EN | FR |
|---|---|---|
| `tower_perks_locked` | The Perks are sealed. Buy every Unlock to open them. | Les atouts sont scellés. Achetez tous les déblocages pour les ouvrir. |

## Dart (not pasted anywhere; French uses NBSP where needed)

```dart
  'tower_perception_dice_hint': {
    AppLanguage.en: 'Perception shows their dice.',
    AppLanguage.fr: 'La Perception révèle leurs dés.',
  },
  'tower_perception_dice_hint_long': {
    AppLanguage.en: 'Not yet legible. Enough Perception, and their dice show.',
    AppLanguage.fr: 'Pas encore lisible. Avec assez de Perception, leurs dés se montrent.',
  },
  'tower_perks_locked': {
    AppLanguage.en: 'The Perks are sealed. Buy every Unlock to open them.',
    AppLanguage.fr: 'Les atouts sont scellés. Achetez tous les déblocages pour les ouvrir.',
  },
```
