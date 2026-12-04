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

I do not know the unlock condition, so the line has a slot, `{how}`, which UX or Core
fills with the existing condition string (for example the stair or the trial that opens
it). A fallback without a slot follows.

| Use | EN | FR |
|---|---|---|
| `tower_perks_locked` | The Perks are sealed. They open {how}. | Les Avantages sont scellés. Ils s’ouvrent {how}. |
| `tower_perks_locked_plain` (no slot) | The Perks are sealed for now. The Tower opens them when it has something to give. | Les Avantages sont scellés pour l’instant. La Tour les ouvre quand elle a quelque chose à offrir. |

If the Perks tab already has another name in French, use that name in place of
« Avantages ». Tell me the unlock condition and I will word it so `{how}` is not needed.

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
    AppLanguage.en: 'The Perks are sealed. They open {how}.',
    AppLanguage.fr: 'Les Avantages sont scellés. Ils s’ouvrent {how}.',
  },
  'tower_perks_locked_plain': {
    AppLanguage.en: 'The Perks are sealed for now. The Tower opens them when it has something to give.',
    AppLanguage.fr: 'Les Avantages sont scellés pour l’instant. La Tour les ouvre quand elle a quelque chose à offrir.',
  },
```
